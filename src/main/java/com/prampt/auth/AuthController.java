package com.prampt.auth;

import com.prampt.common.ApiResponses;
import com.prampt.common.auth.LoginSession;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * 인증 API (A 담당). 지금은 DB가 필요 없는 로그아웃만 있습니다.
 * 회원가입(A-01), 이메일 중복 확인(A-02), 로그인(A-03)은 Employee 테이블 확정 후 추가합니다.
 */
@Tag(name = "A · 인증")
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Operation(summary = "A-04 로그아웃", description = "세션을 무효화합니다. 로그인 상태에서만 호출 가능 (없으면 401).")
    @PostMapping("/logout")
    public ResponseEntity<Void> logout(HttpServletRequest request) {
        LoginSession.logout(request);
        return ApiResponses.noContent();
    }
}
