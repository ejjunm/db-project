package com.prampt.assignment;

import static com.prampt.project.RuleViolation.*;

import com.prampt.assignment.dto.*;
import com.prampt.project.ProjectMapper;
import com.prampt.project.dto.ProjectRow;
import com.prampt.stub.EmployeeRules;
import com.prampt.stub.EmployeeRules.AssignableEmployee;
import java.time.Clock;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * B-09 ~ B-12 투입 조회·등록·기간 수정·취소 (SFR-004).
 * 쓰기는 모두 프로젝트 행을 먼저 잠가서(FOR UPDATE) 같은 프로젝트의 투입 쓰기를 한 줄로 세웁니다.
 * 그래야 "검사 후 등록" 사이에 다른 요청이 끼어들어 DAR-006·007을 함께 통과하는 일이 없습니다.
 */
@Profile("oracle")
@Service
public class AssignmentService {
    private final AssignmentMapper assignmentMapper;
    private final ProjectMapper projectMapper;
    private final EmployeeRules employeeRules;
    private final Clock clock;

    public AssignmentService(AssignmentMapper assignmentMapper, ProjectMapper projectMapper,
                             EmployeeRules employeeRules, Clock clock) {
        this.assignmentMapper = assignmentMapper;
        this.projectMapper = projectMapper;
        this.employeeRules = employeeRules;
        this.clock = clock;
    }

    /** B-09. current가 true면 오늘 투입 중인 것만, false면 전체 이력 */
    @Transactional(readOnly = true)
    public ProjectAssignmentsResponse list(String projectId, boolean current) {
        if (projectMapper.findRow(projectId) == null) throw notFound("프로젝트를 찾을 수 없습니다.");
        LocalDate today = LocalDate.now(clock);
        return new ProjectAssignmentsResponse(
            projectId,
            today,
            assignmentMapper.countHeadcount(projectId, today),
            assignmentMapper.findByProject(projectId, current ? today : null));
    }

    /** B-10. 첫 투입이면 참여도 같은 트랜잭션에서 만듭니다 (DAR-020). */
    @Transactional
    public long create(String projectId, AssignmentRequest request) {
        checkOrder(request.assignStartDate(), request.assignEndDate());
        ProjectRow project = lockProject(projectId);
        AssignableEmployee employee = findEmployee(request.employeeId());
        if (!employee.assignable()) {
            throw conflict("DAR-008", "개발 직군의 재직 직원만 투입할 수 있습니다.");
        }
        checkWithinProject(project, employee, request.assignStartDate(), request.assignEndDate());
        checkOverlap(request.employeeId(), projectId, request.role(),
            request.assignStartDate(), request.assignEndDate(), null);
        if ("PM".equals(request.role()) && assignmentMapper.countOtherPm(projectId, request.employeeId()) > 0) {
            throw conflict("DAR-007", "이 프로젝트에는 이미 다른 PM이 있습니다.");
        }

        if (!assignmentMapper.existsParticipation(request.employeeId(), projectId)) {
            assignmentMapper.insertParticipation(request.employeeId(), projectId);
        }
        NewAssignment assignment = new NewAssignment(projectId, request);
        assignmentMapper.insertAssignment(assignment);
        return assignment.getAssignmentId();
    }

    /** B-11. 직무를 바꿀 때는 이 API로 기존 투입을 끝내고 B-10으로 새로 등록합니다. */
    @Transactional
    public void changePeriod(long assignmentId, AssignmentPeriodRequest request) {
        checkOrder(request.assignStartDate(), request.assignEndDate());
        AssignmentRow assignment = findAssignment(assignmentId);
        ProjectRow project = lockProject(assignment.projectId());
        assignment = findAssignment(assignmentId); // 잠금을 기다리는 동안 취소됐을 수 있음

        // TODO 미정 사항 #4: 이미 시작된 투입은 시작일을 바꾸지 않고 종료일만 수정 (DAR-018 이력 보존)
        boolean started = !LocalDate.now(clock).isBefore(assignment.assignStartDate());
        if (started && !assignment.assignStartDate().equals(request.assignStartDate())) {
            throw conflict("DAR-018", "이미 시작된 투입은 시작일을 바꿀 수 없습니다.");
        }
        checkWithinProject(project, findEmployee(assignment.employeeId()),
            request.assignStartDate(), request.assignEndDate());
        checkOverlap(assignment.employeeId(), assignment.projectId(), assignment.role(),
            request.assignStartDate(), request.assignEndDate(), assignmentId);

        assignmentMapper.updatePeriod(assignmentId, request.assignStartDate(), request.assignEndDate());
    }

    /** B-12. 시작 전만 취소할 수 있고, 그 참여의 마지막 투입이면 참여도 지웁니다 (DAR-018, DAR-020). */
    @Transactional
    public void cancel(long assignmentId) {
        AssignmentRow assignment = findAssignment(assignmentId);
        lockProject(assignment.projectId());
        assignment = findAssignment(assignmentId);

        if (!LocalDate.now(clock).isBefore(assignment.assignStartDate())) {
            throw conflict("DAR-018", "시작일이 지난 투입은 취소할 수 없습니다.");
        }
        assignmentMapper.deleteById(assignmentId);
        if (assignmentMapper.countByParticipation(assignment.employeeId(), assignment.projectId()) == 0) {
            assignmentMapper.deleteParticipation(assignment.employeeId(), assignment.projectId());
        }
    }

    private ProjectRow lockProject(String projectId) {
        ProjectRow project = projectMapper.lockRow(projectId);
        if (project == null) throw notFound("프로젝트를 찾을 수 없습니다.");
        return project;
    }

    private AssignmentRow findAssignment(long assignmentId) {
        AssignmentRow assignment = assignmentMapper.findById(assignmentId);
        if (assignment == null) throw notFound("투입 정보를 찾을 수 없습니다.");
        return assignment;
    }

    private AssignableEmployee findEmployee(String employeeId) {
        return employeeRules.findForAssignment(employeeId)
            .orElseThrow(() -> notFound("직원을 찾을 수 없습니다."));
    }

    private static void checkOrder(LocalDate startDate, LocalDate endDate) {
        if (startDate.isAfter(endDate)) {
            throw badRequest("DAR-005", "투입 시작일은 종료일보다 늦을 수 없습니다.");
        }
    }

    /** DAR-005: 프로젝트 착수일 ~ 실제 종료일 안, 시작일 ≥ 입사일자 */
    private static void checkWithinProject(ProjectRow project, AssignableEmployee employee,
                                           LocalDate startDate, LocalDate endDate) {
        if (startDate.isBefore(project.startDate()) || endDate.isAfter(project.actualEndDate())) {
            throw conflict("DAR-005", "투입 기간은 프로젝트 기간(%s ~ %s) 안에 있어야 합니다."
                .formatted(project.startDate(), project.actualEndDate()));
        }
        if (startDate.isBefore(employee.hireDate())) {
            throw conflict("DAR-005", "투입 시작일은 입사일자(%s)보다 빠를 수 없습니다.".formatted(employee.hireDate()));
        }
    }

    /** DAR-006: 같은 직원·프로젝트·직무의 기간은 겹칠 수 없음 */
    private void checkOverlap(String employeeId, String projectId, String role,
                              LocalDate startDate, LocalDate endDate, Long excludeId) {
        if (assignmentMapper.countOverlap(employeeId, projectId, role, startDate, endDate, excludeId) > 0) {
            throw conflict("DAR-006", "같은 직무로 기간이 겹치는 투입이 이미 있습니다.");
        }
    }
}
