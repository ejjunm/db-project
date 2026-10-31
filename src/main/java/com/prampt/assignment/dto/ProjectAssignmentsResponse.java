package com.prampt.assignment.dto;

import java.time.LocalDate;
import java.util.List;

/** B-09. currentHeadcount는 오늘 투입 중인 직원 수이며 여러 직무로 투입돼도 한 명으로 셉니다 (AS-07). */
public record ProjectAssignmentsResponse(
    String projectId,
    LocalDate baseDate,
    int currentHeadcount,
    List<AssignmentItem> assignments
) {}
