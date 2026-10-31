package com.prampt.assignment.dto;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.time.LocalDate;

/** B-10 투입 등록. 직무 값은 DB CHECK와 같고, 저장 형식은 코드 정의서에서 확정합니다 (DAR-017). */
public record AssignmentRequest(
    @NotNull @Pattern(regexp = "[0-9]{8}") String employeeId,
    @NotNull @Pattern(regexp = "PM|PL|분석가|설계자|프로그래머|테스터") String role,
    @NotNull LocalDate assignStartDate,
    @NotNull LocalDate assignEndDate
) {}
