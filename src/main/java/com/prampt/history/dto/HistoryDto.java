package com.prampt.history.dto;

import java.time.LocalDate;

public record HistoryDto(Long assignmentId, String employeeId, String employeeName,
                         String projectId, String projectName, String role,
                         LocalDate assignStartDate, LocalDate assignEndDate) {}
