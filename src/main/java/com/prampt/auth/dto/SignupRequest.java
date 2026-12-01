package com.prampt.auth.dto;

import com.prampt.common.security.EmailPolicy;
import com.prampt.common.security.PasswordPolicy;
import jakarta.validation.constraints.*;

/**
 * A-01 회원가입 2단계 (계정 만들기). loginId = 이메일.
 * 직원번호·이름·초대 코드는 1단계와 같은 값을 다시 보내고 서버가 한 번 더 본인 확인합니다
 * (1단계 결과를 세션에 들고 있지 않아도 되고, 2단계만 따로 호출해도 우회되지 않음).
 * 학력·입사일·직군은 인사가 등록한 값을 쓰므로 받지 않습니다.
 */
public record SignupRequest(
    @NotBlank String employeeId,
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank @Size(max = 20) String inviteCode,
    @NotBlank String loginId,
    @NotBlank String password
) {
    public SignupVerifyRequest identity() {
        return new SignupVerifyRequest(employeeId, employeeName, inviteCode);
    }

    /** 이메일 소문자 정리(DAR-001), 비밀번호 규칙(SER-002). 실패하면 400 */
    public String checkedLoginId() {
        PasswordPolicy.validate(password);
        return EmailPolicy.normalize(loginId);
    }
}
