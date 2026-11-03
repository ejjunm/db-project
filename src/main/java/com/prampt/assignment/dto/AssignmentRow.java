package com.prampt.assignment.dto;

import java.time.LocalDate;

public record AssignmentRow(
    Long assignmentId,
    String employeeId,
    String projectId,
    String role,
    LocalDate assignStartDate,
    LocalDate assignEndDate
) {}
