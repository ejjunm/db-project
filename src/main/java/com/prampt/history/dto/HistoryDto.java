package com.prampt.history.dto;

import java.time.LocalDate;

/** projectActualEndDate: 프로젝트 실제 종료일(중단일자가 있으면 중단일자). 평가 가능 여부 안내에 사용 (DAR-014) */
public record HistoryDto(Long assignmentId, String employeeId, String employeeName,
                         String projectId, String projectName, String role,
                         LocalDate assignStartDate, LocalDate assignEndDate, LocalDate projectActualEndDate) {}
