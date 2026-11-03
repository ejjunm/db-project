package com.prampt.project.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.time.LocalDate;

/** B-03 등록, B-04 수정 공용. */
public record ProjectRequest(
    @NotBlank @Size(max = 100) String projectName,
    @NotNull LocalDate startDate,
    @NotNull LocalDate endDate,
    @NotNull Long customerId
) {}
