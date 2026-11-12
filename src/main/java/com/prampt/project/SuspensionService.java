package com.prampt.project;

import static com.prampt.project.RuleViolation.*;

import com.prampt.evaluation.service.EvaluationService;
import com.prampt.project.dto.ProjectRow;
import java.time.Clock;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** B-06 ~ B-08 프로젝트 중단 처리·수정·취소 (SFR-003-05) */
@Profile("oracle")
@Service
public class SuspensionService {
    private final ProjectMapper projectMapper;
    private final EvaluationService evaluationService;
    private final Clock clock;

    public SuspensionService(ProjectMapper projectMapper, EvaluationService evaluationService, Clock clock) {
        this.projectMapper = projectMapper;
        this.evaluationService = evaluationService;
        this.clock = clock;
    }

    /** B-06. 수행 중인 프로젝트만 중단할 수 있습니다. */
    @Transactional
    public void suspend(String projectId, LocalDate suspendDate) {
        ProjectRow project = lock(projectId);
        LocalDate today = LocalDate.now(clock);
        if (project.suspendDate() != null) {
            throw conflict("SFR-003-05", "이미 중단된 프로젝트입니다.");
        }
        if (today.isBefore(project.startDate()) || today.isAfter(project.endDate())) {
            throw conflict("SFR-003-05", "수행 중인 프로젝트만 중단할 수 있습니다.");
        }
        checkSuspendDate(project, suspendDate, today);
        apply(projectId, suspendDate);
    }

    /** B-07. 평가 등록 전만 가능합니다 (DAR-014). */
    @Transactional
    public void changeSuspendDate(String projectId, LocalDate suspendDate) {
        ProjectRow project = lockSuspended(projectId);
        checkSuspendDate(project, suspendDate, LocalDate.now(clock));
        // TODO 미정 사항 #1: 앞서 정리된 투입은 되돌리지 않음 (삭제된 행과 원래 종료일이 남지 않음)
        apply(projectId, suspendDate);
    }

    /** B-08. 평가 등록 전만 가능합니다 (DAR-014). */
    @Transactional
    public void cancel(String projectId) {
        lockSuspended(projectId);
        // TODO 미정 사항 #1: 앞서 정리된 투입은 되돌리지 않음
        projectMapper.updateSuspendDate(projectId, null);
    }

    /** 중단일자 이후의 투입을 정리합니다 (DAR-005, DAR-020). 중단일자 ≥ 오늘이라 이미 시작한 투입은 삭제되지 않습니다. */
    private void apply(String projectId, LocalDate suspendDate) {
        projectMapper.updateSuspendDate(projectId, suspendDate);
        projectMapper.deleteAssignmentsStartingAfter(projectId, suspendDate);
        projectMapper.trimAssignmentsEndingAfter(projectId, suspendDate);
        projectMapper.deleteEmptyParticipations(projectId);
    }

    private ProjectRow lock(String projectId) {
        ProjectRow project = projectMapper.lockRow(projectId);
        if (project == null) throw notFound("프로젝트를 찾을 수 없습니다.");
        return project;
    }

    private ProjectRow lockSuspended(String projectId) {
        ProjectRow project = lock(projectId);
        if (project.suspendDate() == null) {
            throw conflict("SFR-003-05", "중단된 프로젝트가 아닙니다.");
        }
        if (evaluationService.existsByProject(projectId)) {
            throw conflict("DAR-014", "평가가 등록된 프로젝트는 중단일자를 바꿀 수 없습니다.");
        }
        return project;
    }

    /** DAR-004: 착수일자 ≤ 중단일자 ≤ 종료일자, 처리하는 날보다 앞설 수 없음 */
    private static void checkSuspendDate(ProjectRow project, LocalDate suspendDate, LocalDate today) {
        if (suspendDate.isBefore(project.startDate()) || suspendDate.isAfter(project.endDate())) {
            throw badRequest("DAR-004", "중단일자는 착수일자와 종료일자 사이여야 합니다.");
        }
        if (suspendDate.isBefore(today)) {
            throw badRequest("DAR-004", "중단일자는 처리하는 날보다 앞설 수 없습니다.");
        }
    }
}
