package com.prampt.project;

import static com.prampt.project.RuleViolation.*;

import com.prampt.common.id.ProjectIdService;
import com.prampt.evaluation.service.EvaluationService;
import com.prampt.project.dto.*;
import java.time.Clock;
import java.time.LocalDate;
import java.util.EnumMap;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** B-01 ~ B-05 프로젝트 조회·등록·수정·등록 취소 */
@Profile("oracle")
@Service
public class ProjectService {
    private final ProjectMapper projectMapper;
    private final ProjectIdService projectIdService;
    private final EvaluationService evaluationService;
    private final Clock clock;

    public ProjectService(ProjectMapper projectMapper, ProjectIdService projectIdService,
                          EvaluationService evaluationService, Clock clock) {
        this.projectMapper = projectMapper;
        this.projectIdService = projectIdService;
        this.evaluationService = evaluationService;
        this.clock = clock;
    }

    /** B-01 */
    @Transactional(readOnly = true)
    public ProjectListResponse search(ProjectSearchCondition condition) {
        LocalDate today = LocalDate.now(clock);
        Map<ProjectStatus, Integer> counts = new EnumMap<>(ProjectStatus.class);
        for (ProjectStatus status : ProjectStatus.values()) counts.put(status, 0);
        for (StatusCount count : projectMapper.countByStatus(today)) counts.put(count.status(), count.projectCount());
        return new ProjectListResponse(projectMapper.search(condition, today), counts);
    }

    /** B-02 */
    @Transactional(readOnly = true)
    public ProjectDetail get(String projectId) {
        ProjectSummary project = projectMapper.findById(projectId, LocalDate.now(clock));
        if (project == null) throw notFound("프로젝트를 찾을 수 없습니다.");
        return ProjectDetail.of(project, evaluationService.existsByProject(projectId));
    }

    /** B-03. 채번과 등록을 한 트랜잭션으로 묶습니다 (AS-17). 없는 고객사는 FK 위반 → 404. */
    @Transactional
    public String create(ProjectRequest request) {
        checkPeriod(request);
        String projectId = projectIdService.next(request.startDate().getYear());
        projectMapper.insert(projectId, request);
        return projectId;
    }

    /** B-04. 착수연도가 바뀌어도 프로젝트번호는 그대로입니다 (SFR-003-03). */
    @Transactional
    public void update(String projectId, ProjectRequest request) {
        checkPeriod(request);
        ProjectRow project = lock(projectId);
        if (evaluationService.hasCustomerEvaluationOutsideCustomer(projectId, request.customerId())) {
            throw conflict("DAR-009", "기존 고객평가 담당자의 소속과 달라지는 발주처 변경은 할 수 없습니다.");
        }
        boolean datesChanged = !project.startDate().equals(request.startDate())
            || !project.endDate().equals(request.endDate());
        if (datesChanged) {
            if (evaluationService.existsByProject(projectId)) {
                throw conflict("DAR-014", "평가가 등록된 프로젝트는 일자를 수정할 수 없습니다.");
            }
            LocalDate suspendDate = project.suspendDate();
            if (suspendDate != null
                && (suspendDate.isBefore(request.startDate()) || suspendDate.isAfter(request.endDate()))) {
                throw conflict("DAR-004", "중단일자가 새 기간을 벗어납니다.");
            }
            LocalDate actualEndDate = suspendDate != null ? suspendDate : request.endDate();
            if (projectMapper.existsAssignmentsOutside(projectId, request.startDate(), actualEndDate)) {
                throw conflict("DAR-005", "새 기간을 벗어나는 투입이 있습니다. 투입 기간을 먼저 조정하세요.");
            }
        }
        projectMapper.update(projectId, request);
    }

    /** B-05. 착수 전만 가능하며 투입 → 참여 → 프로젝트 순서로 삭제합니다 (DAR-020). */
    @Transactional
    public void cancel(String projectId) {
        ProjectRow project = lock(projectId);
        if (!LocalDate.now(clock).isBefore(project.startDate())) {
            throw conflict("SFR-003-02", "착수일자가 지난 프로젝트는 등록을 취소할 수 없습니다. 중단 처리를 이용하세요.");
        }
        projectMapper.deleteAssignments(projectId);
        projectMapper.deleteParticipations(projectId);
        projectMapper.delete(projectId);
    }

    private ProjectRow lock(String projectId) {
        ProjectRow project = projectMapper.lockRow(projectId);
        if (project == null) throw notFound("프로젝트를 찾을 수 없습니다.");
        return project;
    }

    private static void checkPeriod(ProjectRequest request) {
        if (request.startDate().isAfter(request.endDate())) {
            throw badRequest("DAR-004", "착수일자는 종료일자보다 늦을 수 없습니다.");
        }
    }
}
