package com.prampt.assignment.dto;

import jakarta.validation.constraints.NotNull;
import java.time.LocalDate;

/** B-11 투입 기간 수정. */
public record AssignmentPeriodRequest(@NotNull LocalDate assignStartDate, @NotNull LocalDate assignEndDate) {}
