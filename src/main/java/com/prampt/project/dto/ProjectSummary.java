package com.prampt.project.dto;

import java.time.LocalDate;

public record ProjectSummary(
    String projectId,
    String projectName,
    Long customerId,
    String customerName,
    LocalDate startDate,
    LocalDate endDate,
    LocalDate suspendDate,
    LocalDate actualEndDate,
    ProjectStatus status
) {}
