package com.prampt.auth;

import com.prampt.auth.dto.*;
import com.prampt.common.ApiResponses;
import com.prampt.common.auth.LoginSession;
import com.prampt.common.auth.SessionUser;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/**
 * A-01 ~ A-03 (DB 필요). 로그아웃(A-04)은 DB가 필요 없어 AuthController에 있습니다.
 * 세 경로 모두 로그인 없이 호출 가능 (AuthWebConfig.PUBLIC_PATHS).
 */
@Tag(name = "A · 인증")
@Profile("oracle")
@RestController
@RequestMapping("/api/auth")
public class AuthAccountController {
    private final AuthService authService;

    public AuthAccountController(AuthService authService) { this.authService = authService; }

    @Operation(summary = "A-01 회원가입 1단계 본인 확인",
        description = "인사에게 받은 직원번호·초대 코드 + 이름. 없는 번호·불일치 400 SFR-001-03(구분하지 않음), "
            + "초대 코드 만료 400 SFR-001-05, 퇴직자 403 SER-001, 이미 가입 409 SFR-001-04. 성공하면 입사일·직군을 돌려줌")
    @PostMapping("/signup/verify")
    public SignupVerifyResponse verify(@Valid @RequestBody SignupVerifyRequest request) {
        return authService.verify(request);
    }

    @Operation(summary = "A-01 회원가입 2단계 계정 만들기",
        description = "1단계 값 + 이메일·비밀번호. 본인 확인을 다시 하고 계정을 연결(초대 코드는 이때 폐기). 이메일 중복 409 DAR-001, "
            + "그사이 같은 번호로 가입됨 409 SFR-001-04")
    @PostMapping("/signup")
    public ResponseEntity<SignupResponse> signup(@Valid @RequestBody SignupRequest request) {
        return ApiResponses.created(new SignupResponse(authService.signup(request)));
    }

    @Operation(summary = "A-02 이메일(로그인 ID) 중복 확인", description = "형식이 틀리면 400 DAR-001.")
    @GetMapping("/login-id/check")
    public LoginIdCheckResponse checkLoginId(@RequestParam String loginId) {
        return new LoginIdCheckResponse(authService.isLoginIdAvailable(loginId));
    }

    @Operation(summary = "A-03 로그인",
        description = "성공 시 세션에 employeeId·authLevel 저장. 이메일·비밀번호 오류 401, 퇴직자 403.")
    @PostMapping("/login")
    public LoginResponse login(@Valid @RequestBody LoginRequest request, HttpServletRequest httpRequest) {
        SessionUser user = authService.login(request.loginId(), request.password());
        LoginSession.login(httpRequest, user);
        return new LoginResponse(user.employeeId(), user.employeeName(), user.authLevel());
    }
}
