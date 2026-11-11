package com.prampt.evaluation.service;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.employee.EmployeeService;
import com.prampt.evaluation.dto.EvaluationInput;
import com.prampt.evaluation.dto.EvaluationWrite;
import com.prampt.evaluation.mapper.EvaluationMapper;
import com.prampt.project.ProjectRuleService;
import java.time.Clock;
import java.time.LocalDate;
import java.util.TreeSet;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
public class EvaluationRegistrationService {
    private final EvaluationMapper mapper;
    private final ProjectRuleService projects;
    private final AssignmentRuleService assignments;
    private final EmployeeService employees;
    private final Clock clock;

    public EvaluationRegistrationService(EvaluationMapper mapper, ProjectRuleService projects,
            AssignmentRuleService assignments, EmployeeService employees, Clock clock) {
        this.mapper = mapper; this.projects = projects; this.assignments = assignments;
        this.employees = employees; this.clock = clock;
    }

    @Transactional
    public long register(String projectId, EvaluationInput input, String actorId) {
        // B의 일자 변경과 같은 잠금. 검사와 INSERT 사이 프로젝트 상태가 바뀌지 않는다.
        LocalDate end = projects.lockActualEndDate(projectId)
                .orElseThrow(() -> new BusinessException(ErrorCode.NOT_FOUND));
        LocalDate today = LocalDate.now(clock);
        if (!assignments.isParticipant(actorId, projectId)) throw new BusinessException(ErrorCode.ACCESS_DENIED);
        if (!end.isBefore(today)) throw rule("DAR-014", HttpStatus.CONFLICT, "프로젝트 실제 종료일 다음 날부터 평가할 수 있습니다.");
        if (!assignments.isParticipant(input.evaluateeEmployeeId(), projectId))
            throw rule("DAR-009", HttpStatus.BAD_REQUEST, "피평가자는 해당 프로젝트 참여자여야 합니다.");

        // 서로 다른 프로젝트에서 같은 직원을 평가할 때도 직원 잠금 순서를 통일한다.
        for (String id : new TreeSet<>(List.of(actorId, input.evaluateeEmployeeId()))) {
            if (!employees.lockActive(id))
                throw rule("DAR-009", HttpStatus.CONFLICT, "평가자·입력자와 피평가자는 재직 중이어야 합니다.");
        }
        boolean pm = assignments.isProjectManager(actorId, projectId);
        switch (input.evaluationType()) {
            case "고객" -> {
                if (!pm) throw rule("DAR-011", HttpStatus.FORBIDDEN, "고객평가는 해당 프로젝트 PM만 입력할 수 있습니다.");
                if (input.evaluatorContactId() == null)
                    throw rule("DAR-012", HttpStatus.BAD_REQUEST, "고객평가에는 고객사 담당자가 필요합니다.");
                if (!projects.isProjectCustomerContact(projectId, input.evaluatorContactId()))
                    throw rule("DAR-009", HttpStatus.BAD_REQUEST, "평가자는 프로젝트 발주처 소속 담당자여야 합니다.");
                // 고객이 PM을 평가하고 PM이 입력하는 것은 허용한다. 본인 결과 조회는 별도로 금지한다.
            }
            case "PM", "동료" -> {
                if (input.evaluatorContactId() != null)
                    throw rule("DAR-012", HttpStatus.BAD_REQUEST, "직원 평가에는 고객사 담당자를 지정할 수 없습니다.");
                if (actorId.equals(input.evaluateeEmployeeId()))
                    throw rule("DAR-010", HttpStatus.BAD_REQUEST, "자기 자신을 평가할 수 없습니다.");
                if ("PM".equals(input.evaluationType()) != pm)
                    throw rule("DAR-011", HttpStatus.FORBIDDEN, "PM은 PM평가, PM 이외 참여자는 동료평가를 사용해야 합니다.");
            }
            default -> throw new BusinessException(ErrorCode.INVALID_INPUT);
        }
        EvaluationWrite row = new EvaluationWrite(projectId, input, actorId, today);
        // H2와 Oracle의 nullable UNIQUE 의미 차이와 무관하게 동일 출처를 선검사한다.
        // 같은 프로젝트의 등록은 위 행 잠금으로 직렬화하며 DB UNIQUE도 최종 방어로 유지한다.
        if (mapper.countSource(row) > 0) throw duplicate();
        try { mapper.insert(row); }
        catch (DuplicateKeyException ex) { throw duplicate(); }
        return row.evaluationId;
    }

    private BusinessException duplicate() {
        return rule("DAR-013", HttpStatus.CONFLICT, "같은 프로젝트·유형·평가자·피평가자의 평가가 이미 있습니다.");
    }
    private BusinessException rule(String code, HttpStatus status, String message) {
        return new BusinessException(code, status, message);
    }
}
