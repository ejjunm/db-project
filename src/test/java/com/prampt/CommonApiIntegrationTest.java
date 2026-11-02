package com.prampt;

import com.prampt.common.*;
import jakarta.servlet.RequestDispatcher;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.net.URI;
import java.sql.SQLException;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestComponent;
import org.springframework.context.annotation.Import;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.CannotGetJdbcConnectionException;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import static org.hamcrest.Matchers.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@SpringBootTest
@AutoConfigureMockMvc
@Import(CommonApiIntegrationTest.FixtureController.class)
class CommonApiIntegrationTest {
    @Autowired MockMvc mvc;

    @Test void demoLoginIsNotExposedByNormalApplication() throws Exception {
        mvc.perform(get("/api/demo/session")).andExpect(status().isNotFound());
        mvc.perform(post("/api/demo/session/MANAGER")).andExpect(status().isNotFound());
    }

    // 이 컨트롤러는 src/test에만 존재하며 배포 JAR에는 포함되지 않습니다.
    @RestController
    @TestComponent
    @RequestMapping("/__test/common")
    static class FixtureController {
        record CreateInput(@NotBlank String name, @Min(1) int level) {}
        @GetMapping("/ok") ResponseEntity<Map<String, String>> ok() {
            return ApiResponses.ok(Map.of("name", "한글"));
        }
        @PostMapping("/create") ResponseEntity<Map<String, Long>> create(@Valid @RequestBody CreateInput input) {
            return ApiResponses.created(URI.create("/api/items/7"), Map.of("id", 7L));
        }
        @PostMapping("/created-id") ResponseEntity<Map<String, Long>> createdId() {
            return ApiResponses.created(Map.of("id", 7L));
        }
        @DeleteMapping("/empty") ResponseEntity<Void> empty() { return ApiResponses.noContent(); }
        @GetMapping("/rule") void rule() {
            throw new BusinessException("SAMPLE_CONFLICT", HttpStatus.CONFLICT, "이미 등록된 항목입니다.");
        }
        @GetMapping("/auth") void auth() { throw new BusinessException(ErrorCode.AUTH_REQUIRED); }
        @GetMapping("/number") Map<String, Integer> number(@RequestParam @Min(1) int number) {
            return Map.of("number", number);
        }
        @NotNull @GetMapping("/bad-return") String badReturn() { return null; }
        @GetMapping("/status") void status() { throw new ResponseStatusException(HttpStatus.NOT_FOUND, "PRIVATE_DETAIL"); }
        @GetMapping("/internal") void internal() { throw new IllegalStateException("PRIVATE_DETAIL"); }
        @GetMapping("/database/{code}") void database(@PathVariable int code) {
            SQLException wrapper = new SQLException("PRIVATE_SQL", "", 0);
            wrapper.setNextException(new SQLException("PRIVATE_SQL", "", code));
            throw new DataIntegrityViolationException("PRIVATE_SQL", wrapper);
        }
        @GetMapping("/connection") void connection() {
            throw new CannotGetJdbcConnectionException("PRIVATE_CONNECTION");
        }
    }

    @Test void successIsPlainJsonAndCreationIs201() throws Exception {
        mvc.perform(get("/__test/common/ok")).andExpect(status().isOk())
            .andExpect(content().json("{\"name\":\"한글\"}", true));
        mvc.perform(post("/__test/common/create").contentType(MediaType.APPLICATION_JSON)
                .content("{\"name\":\"항목\",\"level\":1}"))
            .andExpect(status().isCreated()).andExpect(header().string("Location", "/api/items/7"))
            .andExpect(content().json("{\"id\":7}", true));
        mvc.perform(post("/__test/common/created-id")).andExpect(status().isCreated())
            .andExpect(content().json("{\"id\":7}", true));
        mvc.perform(delete("/__test/common/empty")).andExpect(status().isNoContent()).andExpect(content().string(""));
    }

    @Test void businessCodeAndMessageArePreserved() throws Exception {
        mvc.perform(get("/__test/common/rule")).andExpect(status().isConflict())
            .andExpect(content().json("{\"code\":\"SAMPLE_CONFLICT\",\"message\":\"이미 등록된 항목입니다.\"}", true));
        mvc.perform(get("/__test/common/auth")).andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.code").value("AUTH_REQUIRED"));
    }

    @Test void invalidJsonValidationAndUnknownFieldsAre400() throws Exception {
        for (String body : new String[]{"{", "", "{\"name\":\"\",\"level\":1}",
                "{\"name\":\"항목\",\"level\":0}", "{\"name\":\"항목\",\"level\":1,\"authLevel\":\"경영진\"}"}) {
            mvc.perform(post("/__test/common/create").contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("INVALID_INPUT"))
                .andExpect(jsonPath("$.*", hasSize(2)));
        }
    }

    @Test void parameterValidationAndTypeErrorsAre400() throws Exception {
        for (String query : new String[]{"", "?number=abc", "?number=0"}) {
            mvc.perform(get("/__test/common/number" + query)).andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("INVALID_INPUT"));
        }
    }

    @Test void invalidControllerReturnIs500NotInputError() throws Exception {
        mvc.perform(get("/__test/common/bad-return")).andExpect(status().isInternalServerError())
            .andExpect(jsonPath("$.code").value("INTERNAL_ERROR"));
    }

    @Test void missingRouteIs404() throws Exception {
        mvc.perform(get("/api/no-such-endpoint")).andExpect(status().isNotFound())
            .andExpect(jsonPath("$.code").value("NOT_FOUND"));
    }

    @Test void unsupportedMethodKeeps405AndAllowHeader() throws Exception {
        mvc.perform(post("/__test/common/ok")).andExpect(status().isMethodNotAllowed())
            .andExpect(header().string("Allow", containsString("GET")))
            .andExpect(jsonPath("$.code").value("METHOD_NOT_ALLOWED"));
    }

    @Test void unsupportedContentAndAcceptKeep415And406() throws Exception {
        mvc.perform(post("/__test/common/create").contentType(MediaType.TEXT_PLAIN).content("hello"))
            .andExpect(status().isUnsupportedMediaType()).andExpect(jsonPath("$.code").value("UNSUPPORTED_MEDIA_TYPE"));
        mvc.perform(get("/__test/common/ok").accept(MediaType.TEXT_PLAIN))
            .andExpect(status().isNotAcceptable()).andExpect(jsonPath("$.code").value("NOT_ACCEPTABLE"));
    }

    @ParameterizedTest
    @CsvSource({"1,409,DB_DUPLICATE", "2291,404,DB_PARENT_NOT_FOUND", "2292,409,DB_REFERENCED", "2290,400,DB_CHECK", "99999,500,DATABASE_ERROR"})
    void oracleCodesIncludingChainedSqlExceptions(int vendorCode, int statusCode, String code) throws Exception {
        mvc.perform(get("/__test/common/database/" + vendorCode)).andExpect(status().is(statusCode))
            .andExpect(jsonPath("$.code").value(code)).andExpect(jsonPath("$.*", hasSize(2)))
            .andExpect(content().string(not(containsString("PRIVATE_SQL"))));
    }

    @Test void connectionFailureIs503() throws Exception {
        mvc.perform(get("/__test/common/connection")).andExpect(status().isServiceUnavailable())
            .andExpect(jsonPath("$.code").value("SERVICE_UNAVAILABLE"));
    }

    @Test void unexpectedFailureHidesInternalMessage() throws Exception {
        mvc.perform(get("/__test/common/internal")).andExpect(status().isInternalServerError())
            .andExpect(content().json("{\"code\":\"INTERNAL_ERROR\",\"message\":\"서버 오류가 발생했습니다.\"}", true));
        mvc.perform(get("/__test/common/status")).andExpect(status().isNotFound())
            .andExpect(jsonPath("$.code").value("NOT_FOUND"))
            .andExpect(content().string(not(containsString("PRIVATE_DETAIL"))));
    }

    @Test void servletErrorUsesSameShape() throws Exception {
        mvc.perform(get("/error").requestAttr(RequestDispatcher.ERROR_STATUS_CODE, 500))
            .andExpect(status().isInternalServerError()).andExpect(jsonPath("$.code").value("INTERNAL_ERROR"))
            .andExpect(jsonPath("$.*", hasSize(2)));
        mvc.perform(get("/error")).andExpect(status().isNotFound());
    }

}
