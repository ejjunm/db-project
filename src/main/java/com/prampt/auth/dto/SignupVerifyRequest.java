package com.prampt.auth.dto;

import com.prampt.common.security.InviteCode;
import com.prampt.employee.EmployeeIdPolicy;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/**
 * A-01 회원가입 1단계 본인 확인: 인사에게 받은 직원번호 + 초대 코드, 그리고 이름.
 * 주민등록번호는 받지 않음 (웹 가입 화면에서 주민번호를 받는 것은 개인정보보호법상 피해야 하고, 생년월일로 추측도 쉬움).
 */
public record SignupVerifyRequest(
    @NotBlank String employeeId,
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank @Size(max = 20) String inviteCode
) {
    /** 형식 검사 + 값 정리 (직원번호 SFR-001-03). 초대 코드는 대소문자·하이픈 무시 */
    public SignupVerifyRequest checked() {
        return new SignupVerifyRequest(EmployeeIdPolicy.validate(employeeId), employeeName.strip(), InviteCode.normalize(inviteCode));
    }
}
