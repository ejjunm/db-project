package com.prampt.evaluation.controller;

import com.prampt.common.access.CAccess;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.auth.SessionUser;
import com.prampt.evaluation.dto.EvaluationInput;
import com.prampt.evaluation.dto.ProjectPeopleDtos.*;
import com.prampt.evaluation.service.EvaluationRegistrationService;
import com.prampt.evaluation.service.ProjectPeopleService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import java.util.List;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@RequestMapping("/api/projects/{projectId}")
@Tag(name = "C 평가 등록")
public class ProjectEvaluationController {
    private final ProjectPeopleService people;
    private final EvaluationRegistrationService evaluations;
    public ProjectEvaluationController(ProjectPeopleService people, EvaluationRegistrationService evaluations) {
        this.people = people; this.evaluations = evaluations;
    }

    @CAccess(managerOnly = false) @GetMapping("/members")
    @Operation(summary = "C-10 프로젝트 참여자 목록", description = "해당 프로젝트 참여자 또는 경영진. 과거 참여도 포함하며 같은 직원의 직무를 roles 배열로 묶습니다. 퇴직자는 평가 대상이 아니므로 제외합니다(AS-04).")
    public List<Member> members(@PathVariable @Pattern(regexp = "P[0-9]{7}") String projectId, @LoginUser SessionUser user) {
        return people.members(projectId, user);
    }

    @CAccess(managerOnly = false) @GetMapping("/customer-contacts")
    @Operation(summary = "C-11 발주처 담당자 목록", description = "해당 프로젝트 PM만 조회. 경영진 권한만으로는 접근할 수 없습니다.")
    public List<Contact> contacts(@PathVariable @Pattern(regexp = "P[0-9]{7}") String projectId, @LoginUser SessionUser user) {
        return people.contacts(projectId, user.employeeId());
    }

    @CAccess(managerOnly = false) @PostMapping("/evaluations")
    @Operation(summary = "C-12 고객·PM·동료 평가 등록", description = "실제 종료일 다음 날부터 등록. 점수는 각각 1~5 정수, 코멘트는 선택·최대 1000자. 고객은 evaluatorContactId 필수, PM·동료는 생략. 평가자·입력자·평가일은 서버가 정합니다. 중복은 409 DAR-013입니다.")
    public ResponseEntity<Map<String, Long>> register(@PathVariable @Pattern(regexp = "P[0-9]{7}") String projectId,
            @Valid @RequestBody EvaluationInput input, @LoginUser SessionUser user) {
        return ResponseEntity.status(201).body(Map.of("evaluationId", evaluations.register(projectId, input, user.employeeId())));
    }
}
