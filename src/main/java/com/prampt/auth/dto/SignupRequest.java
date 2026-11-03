package com.prampt.auth.dto;

import com.prampt.common.code.CodeValues;
import com.prampt.common.security.EmailPolicy;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.EmployeeIdPolicy;
import jakarta.validation.constraints.*;
import java.time.LocalDate;

/** A-01 회원가입 요청. loginId = 이메일. 직원번호는 발급받은 번호를 입력. */
public record SignupRequest(
    @NotBlank String loginId,
    @NotBlank String password,
    @NotBlank String employeeId,
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank String rrn,
    @NotBlank @Pattern(regexp = CodeValues.FINAL_EDUCATION) String finalEducation,
    @NotNull LocalDate hireDate,
    @NotBlank @Pattern(regexp = CodeValues.JOB_GROUP) String jobGroup
) {
    /**
     * 업무 규칙 검사 + 값 정리. 서비스 첫 줄에서 호출합니다.
     * 이메일 소문자, 주민번호 숫자 13자리, 이름 앞뒤 공백 제거한 새 객체를 돌려줍니다.
     * 실패: DAR-001(이메일) / SER-002(비밀번호) / DAR-002(주민번호) / SFR-001-03(직원번호) 400.
     * 중복(이메일·직원번호·주민번호 해시)은 DB UNIQUE/PK로 409.
     */
    public SignupRequest checked() {
        String email = EmailPolicy.normalize(loginId);
        PasswordPolicy.validate(password);
        String rrnDigits = RrnCipher.normalize(rrn);
        String id = EmployeeIdPolicy.validate(employeeId, hireDate);
        return new SignupRequest(email, password, id, employeeName.strip(), rrnDigits, finalEducation, hireDate, jobGroup);
    }
}
