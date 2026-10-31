package com.prampt.assignment.dto;

import java.time.LocalDate;

public record AssignmentItem(
    Long assignmentId,
    String employeeId,
    String employeeName,
    String role,
    LocalDate assignStartDate,
    LocalDate assignEndDate
) {}
