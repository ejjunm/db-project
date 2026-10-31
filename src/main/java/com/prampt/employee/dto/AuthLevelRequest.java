package com.prampt.employee.dto;

import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;

/** A-16 권한 변경 (경영진 전용). */
public record AuthLevelRequest(@NotBlank @Pattern(regexp = CodeValues.AUTH_LEVEL) String authLevel) {}
