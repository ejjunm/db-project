package com.prampt.auth.dto;

import com.prampt.common.security.RrnCipher;
import com.prampt.employee.EmployeeIdPolicy;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** A-01 회원가입 1단계 본인 확인: 인사에게 받은 직원번호 + 인사가 등록한 이름·주민번호 */
public record SignupVerifyRequest(
    @NotBlank String employeeId,
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank String rrn
) {
    /** 형식 검사 + 값 정리 (직원번호 SFR-001-03, 주민번호 DAR-002 400) */
    public SignupVerifyRequest checked() {
        return new SignupVerifyRequest(EmployeeIdPolicy.validate(employeeId), employeeName.strip(), RrnCipher.normalize(rrn));
    }
}
