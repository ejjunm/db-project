package com.prampt.common.auth;

import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestComponent;
import org.springframework.context.annotation.Import;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.web.bind.annotation.*;

/** A-공통1(로그인 확인), A-공통2(권한 확인), @LoginUser, A-04 로그아웃 통합 테스트. DB 불필요. */
@SpringBootTest
@AutoConfigureMockMvc
@Import({AuthInterceptorIntegrationTest.LoginOnlyController.class, AuthInterceptorIntegrationTest.ManagerClassController.class,
    AuthInterceptorIntegrationTest.PeopleClassController.class, AuthInterceptorIntegrationTest.PublicController.class})
class AuthInterceptorIntegrationTest {
    @Autowired MockMvc mvc;

    static final SessionUser EMPLOYEE = new SessionUser("20260001", "김직원", "일반직원");
    static final SessionUser MANAGER = new SessionUser("20200001", "박경영", "경영진");
    static final SessionUser HR = new SessionUser("20200007", "문인사", "인사관리");

    // 테스트 전용 컨트롤러 (배포 JAR에는 포함되지 않음). /api/** 아래라 인터셉터가 적용됨.
    @RestController @TestComponent @RequestMapping("/api/__test-a")
    static class LoginOnlyController {
        @GetMapping("/me") Map<String, String> me(@LoginUser SessionUser user) {
            return Map.of("employeeId", user.employeeId(), "authLevel", user.authLevel());
        }
        @ManagerOnly @GetMapping("/manager") Map<String, Boolean> manager() { return Map.of("ok", true); }
    }

    @ManagerOnly @RestController @TestComponent @RequestMapping("/api/__test-a/admin")
    static class ManagerClassController {
        @GetMapping Map<String, Boolean> any() { return Map.of("ok", true); }
    }

    // 클래스는 인사·경영진, 메서드 하나만 경영진 전용으로 좁힘 (메서드 쪽이 우선)
    @AllowRoles({"경영진", "인사관리"}) @RestController @TestComponent @RequestMapping("/api/__test-a/people")
    static class PeopleClassController {
        @GetMapping Map<String, Boolean> any() { return Map.of("ok", true); }
        @ManagerOnly @GetMapping("/exec") Map<String, Boolean> exec() { return Map.of("ok", true); }
    }

    // 로그인 예외 경로(AuthWebConfig.PUBLIC_PATHS의 /api/common-check/**) 아래 테스트 컨트롤러
    @RestController @TestComponent @RequestMapping("/api/common-check/__test-a")
    static class PublicController {
        @GetMapping Map<String, Boolean> open() { return Map.of("ok", true); }
    }

    private static MockHttpSession sessionOf(SessionUser user) {
        MockHttpSession s = new MockHttpSession();
        s.setAttribute(LoginSession.KEY, user);
        return s;
    }

    @Test void noSessionIs401() throws Exception {
        mvc.perform(get("/api/__test-a/me")).andExpect(status().isUnauthorized())
            .andExpect(jsonPath("$.code").value("SER-001"));
        mvc.perform(get("/api/__test-a/manager")).andExpect(status().isUnauthorized());
    }

    @Test void loginUserIsInjected() throws Exception {
        mvc.perform(get("/api/__test-a/me").session(sessionOf(EMPLOYEE))).andExpect(status().isOk())
            .andExpect(jsonPath("$.employeeId").value("20260001"))
            .andExpect(jsonPath("$.authLevel").value("일반직원"));
    }

    @Test void managerOnlyMethod() throws Exception {
        mvc.perform(get("/api/__test-a/manager").session(sessionOf(EMPLOYEE))).andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("SER-005"));
        mvc.perform(get("/api/__test-a/manager").session(sessionOf(MANAGER))).andExpect(status().isOk());
    }

    @Test void managerOnlyClass() throws Exception {
        mvc.perform(get("/api/__test-a/admin").session(sessionOf(EMPLOYEE))).andExpect(status().isForbidden());
        mvc.perform(get("/api/__test-a/admin").session(sessionOf(MANAGER))).andExpect(status().isOk());
    }

    @Test void hrIsNotManager() throws Exception {
        mvc.perform(get("/api/__test-a/manager").session(sessionOf(HR))).andExpect(status().isForbidden());
        mvc.perform(get("/api/__test-a/admin").session(sessionOf(HR))).andExpect(status().isForbidden());
    }

    @Test void allowRolesClassWithMethodOverride() throws Exception {
        mvc.perform(get("/api/__test-a/people").session(sessionOf(EMPLOYEE))).andExpect(status().isForbidden())
            .andExpect(jsonPath("$.code").value("SER-005"));
        mvc.perform(get("/api/__test-a/people").session(sessionOf(HR))).andExpect(status().isOk());
        mvc.perform(get("/api/__test-a/people").session(sessionOf(MANAGER))).andExpect(status().isOk());
        mvc.perform(get("/api/__test-a/people/exec").session(sessionOf(HR))).andExpect(status().isForbidden());
        mvc.perform(get("/api/__test-a/people/exec").session(sessionOf(MANAGER))).andExpect(status().isOk());
    }

    @Test void signupVerifyIsPublic() throws Exception {
        // DB 없는 테스트 컨텍스트라 컨트롤러는 없지만 로그인 확인(401)에 걸리지 않아야 함
        mvc.perform(post("/api/auth/signup/verify")).andExpect(status().is(org.hamcrest.Matchers.not(401)));
    }

    @Test void publicPathsSkipLogin() throws Exception {
        mvc.perform(get("/api/common-check/__test-a")).andExpect(status().isOk());
    }

    @Test void unknownApiPathStays404() throws Exception {
        mvc.perform(get("/api/no-such-endpoint")).andExpect(status().isNotFound());
    }

    @Test void logout() throws Exception {
        mvc.perform(post("/api/auth/logout")).andExpect(status().isUnauthorized());
        MockHttpSession session = sessionOf(EMPLOYEE);
        mvc.perform(post("/api/auth/logout").session(session)).andExpect(status().isNoContent());
        assertTrue(session.isInvalid());
    }
}
