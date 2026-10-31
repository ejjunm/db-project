package com.prampt.project.dto;

import java.time.LocalDate;

/** 규칙 검사용 프로젝트 일자. 잠금 조회(FOR UPDATE) 결과로도 씁니다. */
public record ProjectRow(String projectId, LocalDate startDate, LocalDate endDate, LocalDate suspendDate) {
    /** 실제 종료일 = NVL(SuspendDate, EndDate) */
    public LocalDate actualEndDate() { return suspendDate != null ? suspendDate : endDate; }
}
