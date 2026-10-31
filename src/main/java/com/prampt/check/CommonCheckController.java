package com.prampt.check;

import com.prampt.common.*;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("api-check")
@RequestMapping("/api/common-check")
public class CommonCheckController {
    public record CreateRequest(@NotBlank String name) {}

    @GetMapping("/ok")
    public ResponseEntity<Map<String, Boolean>> ok() {
        return ApiResponses.ok(Map.of("ok", true));
    }

    @PostMapping("/items")
    public ResponseEntity<Map<String, Long>> create(
            @Valid @RequestBody CreateRequest request) {
        return ApiResponses.created(Map.of("id", 1L));
    }

    @DeleteMapping("/items/{id}")
    public ResponseEntity<Void> delete(@PathVariable long id) {
        return ApiResponses.noContent();
    }

    @GetMapping("/error/{status}")
    public void error(@PathVariable int status) {
        if (status == 500) {
            throw new IllegalStateException("INTERNAL_TEST_DETAIL");
        }
        throw new BusinessException(switch (status) {
            case 401 -> ErrorCode.AUTH_REQUIRED;
            case 403 -> ErrorCode.ACCESS_DENIED;
            case 404 -> ErrorCode.NOT_FOUND;
            case 409 -> ErrorCode.CONFLICT;
            case 503 -> ErrorCode.SERVICE_UNAVAILABLE;
            default -> ErrorCode.INVALID_INPUT;
        });
    }
}
