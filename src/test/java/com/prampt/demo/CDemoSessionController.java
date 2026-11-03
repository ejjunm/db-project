package com.prampt.demo;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.util.Map;
import org.springframework.boot.test.context.TestComponent;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@TestComponent
@RestController
@RequestMapping("/api/demo/session")
@Tag(name = "00 테스트 세션", description = "테스트 전용 계정 전환. 운영 로그인은 A 담당 기능입니다.")
public class CDemoSessionController {
    public enum DemoRole { MANAGER, EMPLOYEE }

    @PostMapping("/{role}")
    @Operation(summary = "1. 테스트 계정 선택", description = "MANAGER=경영진(20240001), EMPLOYEE=일반직원(20240002). 같은 브라우저의 Swagger 요청에 세션 쿠키가 사용됩니다.")
    public Map<String, Object> select(@PathVariable DemoRole role, HttpServletRequest request) {
        HttpSession previous = request.getSession(false);
        if (previous != null) previous.invalidate();
        HttpSession session = request.getSession(true);
        session.setAttribute("employeeId", role == DemoRole.MANAGER ? "20240001" : "20240002");
        session.setAttribute("authLevel", role == DemoRole.MANAGER ? "경영진" : "일반직원");
        return current(request);
    }

    @GetMapping
    @Operation(summary = "현재 테스트 계정 확인")
    public Map<String, Object> current(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("employeeId") == null) return Map.of("loggedIn", false);
        return Map.of("loggedIn", true, "employeeId", session.getAttribute("employeeId"),
                "authLevel", session.getAttribute("authLevel"));
    }

    @DeleteMapping
    @Operation(summary = "테스트 로그아웃", description = "실행 후 업무 API를 호출하면 401을 확인할 수 있습니다.")
    public ResponseEntity<Void> logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
        return ResponseEntity.noContent().build();
    }
}
