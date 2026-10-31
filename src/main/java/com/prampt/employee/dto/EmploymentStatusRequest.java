package com.prampt.employee.dto;

import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/** A-18 퇴직 처리·되돌리기 (경영진 전용). 삭제하지 않고 상태만 변경 (DAR-018). */
public record EmploymentStatusRequest(
    @NotBlank @Pattern(regexp = CodeValues.EMPLOYMENT_STATUS) String employmentStatus
) {}
