package com.prampt.assignment.dto;

import java.time.LocalDate;

/**
 * B-09 조회 결과 한 행. currentHeadcount는 분석 함수로 계산한 "오늘 투입 중인 직원 수"라 모든 행에 같은 값이 들어갑니다.
 * 목록과 인원 수를 쿼리 한 번으로 가져오기 위한 내부 행이며, API 응답은 AssignmentItem 으로 바꿔서 돌려줍니다.
 */
public record AssignmentListRow(
    Long assignmentId,
    String employeeId,
    String employeeName,
    String role,
    LocalDate assignStartDate,
    LocalDate assignEndDate,
    int currentHeadcount
) {
    public AssignmentItem toItem() {
        return new AssignmentItem(assignmentId, employeeId, employeeName, role, assignStartDate, assignEndDate);
    }
}
