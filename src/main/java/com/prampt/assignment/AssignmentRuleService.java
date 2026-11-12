package com.prampt.assignment;

import java.time.Clock;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * A·C 담당이 호출하는 B 메서드 중 투입·참여 기준인 것.
 * Project 기준 메서드는 project.ProjectRuleService에 있습니다.
 */
@Profile("oracle")
@Service
@Transactional(readOnly = true)
public class AssignmentRuleService {
    private final AssignmentMapper mapper;
    private final Clock clock;

    public AssignmentRuleService(AssignmentMapper mapper, Clock clock) {
        this.mapper = mapper;
        this.clock = clock;
    }

    /** #3 끝나지 않은(종료일 > 오늘) 투입이 있는지. 오늘 끝나는 투입은 제외. A-15 직군 변경, A-18 퇴직 처리 */
    public boolean hasOpenAssignment(String employeeId) {
        return mapper.existsOpenAssignment(employeeId, LocalDate.now(clock));
    }

    /** #4 newHireDate보다 먼저 시작한 투입이 있는지. A-15 입사일자 변경 (DAR-005) */
    public boolean hasAssignmentBefore(String employeeId, LocalDate newHireDate) {
        return mapper.existsAssignmentBefore(employeeId, newHireDate);
    }

    /** #6 프로젝트 참여자인지. C-10 참여자 목록 권한 (SER-004) */
    public boolean isParticipant(String employeeId, String projectId) {
        return mapper.existsParticipation(employeeId, projectId);
    }

    /** #7 해당 프로젝트의 PM인지. C-11, C-12 (DAR-011) */
    public boolean isProjectManager(String employeeId, String projectId) {
        return mapper.isProjectManager(employeeId, projectId);
    }
}
