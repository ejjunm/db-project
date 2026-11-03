package com.prampt.assignment.dto;

/** 투입 등록·기간 수정 규칙 검사 결과. 두 규칙을 쿼리 한 번으로 확인합니다. */
public record AssignmentRuleCheck(
    boolean overlap,   // DAR-006 같은 직원·프로젝트·직무의 기간 겹침
    boolean otherPm    // DAR-007 다른 직원의 PM 투입 (PM으로 등록할 때만 검사)
) {}
