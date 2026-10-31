package com.prampt.project.dto;

import java.time.LocalDate;

/** hasEvaluation이 true면 일자·중단 수정이 막힙니다 (DAR-014). */
public record ProjectDetail(
    String projectId,
    String projectName,
    Long customerId,
    String customerName,
    LocalDate startDate,
    LocalDate endDate,
    LocalDate suspendDate,
    LocalDate actualEndDate,
    ProjectStatus status,
    boolean hasEvaluation
) {
    public static ProjectDetail of(ProjectSummary p, boolean hasEvaluation) {
        return new ProjectDetail(p.projectId(), p.projectName(), p.customerId(), p.customerName(),
            p.startDate(), p.endDate(), p.suspendDate(), p.actualEndDate(), p.status(), hasEvaluation);
    }
}
