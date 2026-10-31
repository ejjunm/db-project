package com.prampt.employee.dto;

import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.*;

/**
 * A-06 내 정보 수정. 이름·학력만 (SER-003).
 * 다른 필드가 오면 400: application.yml의 fail-on-unknown-properties=true로 자동 처리됩니다.
 */
public record UpdateMeRequest(
    @NotBlank @Size(max = 50) String employeeName,
    @NotBlank @Pattern(regexp = CodeValues.FINAL_EDUCATION) String finalEducation
) {}
