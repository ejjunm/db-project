package com.prampt.employee.dto;

import com.prampt.common.code.CodeValues;
import com.prampt.common.security.RrnCipher;
import jakarta.validation.constraints.*;
import java.time.LocalDate;

/**
 * A-19 직원 등록 (인사). 입사(예정)자의 기본 신원 정보. 직원번호는 시스템이 입사연도 기준으로 발급.
 * 기술등급은 선택 (경력 확인 후 나중에 부여해도 됨). 권한은 항상 일반직원으로 시작.
 */
public record RegisterEmployeeRequest(
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank String rrn,
    @NotBlank @Pattern(regexp = CodeValues.FINAL_EDUCATION) String finalEducation,
    @NotNull LocalDate hireDate,
    @NotBlank @Pattern(regexp = CodeValues.JOB_GROUP) String jobGroup,
    @Pattern(regexp = CodeValues.TECH_GRADE) String techGrade
) {
    /** 이름 앞뒤 공백 제거, 주민번호 숫자 13자리 (DAR-002 400) */
    public RegisterEmployeeRequest checked() {
        return new RegisterEmployeeRequest(employeeName.strip(), RrnCipher.normalize(rrn), finalEducation, hireDate,
            jobGroup, techGrade == null || techGrade.isBlank() ? null : techGrade);
    }
}
