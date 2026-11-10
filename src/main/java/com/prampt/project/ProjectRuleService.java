package com.prampt.project;

import java.time.LocalDate;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.annotation.Propagation;

/**
 * C 담당이 호출하는 B 메서드 중 Project 테이블 기준인 것.
 * 투입·참여 기준 메서드는 assignment.AssignmentRuleService에 있습니다.
 */
@Profile("oracle")
@Service
@Transactional(readOnly = true)
public class ProjectRuleService {
    private final ProjectMapper mapper;

    public ProjectRuleService(ProjectMapper mapper) { this.mapper = mapper; }

    /** #8 고객사 담당자가 그 프로젝트 발주처 소속인지. C-12 고객평가 (DAR-009) */
    public boolean isProjectCustomerContact(String projectId, long contactId) {
        return mapper.isCustomerContact(projectId, contactId);
    }

    /** 실제 종료일 = NVL(중단일자, 종료일자). C-12 평가 시점 (DAR-014). 없는 프로젝트면 empty */
    public Optional<LocalDate> findActualEndDate(String projectId) {
        return Optional.ofNullable(mapper.findActualEndDate(projectId));
    }

    /** C-12와 B의 일자 변경을 같은 프로젝트 행 잠금으로 직렬화한다. 호출자의 쓰기 트랜잭션 필수. */
    @Transactional(propagation = Propagation.MANDATORY)
    public Optional<LocalDate> lockActualEndDate(String projectId) {
        return Optional.ofNullable(mapper.lockRow(projectId)).map(row -> row.actualEndDate());
    }
}
