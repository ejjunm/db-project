package com.prampt.assignment;

import com.prampt.assignment.dto.*;
import com.prampt.common.ApiResponses;
import com.prampt.stub.ManagerAccess;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** B-09 ~ B-12. 모두 경영진 전용입니다 (SER-005). */
@Profile("oracle")
@RestController
@RequestMapping("/api")
public class AssignmentController {
    private final AssignmentService assignmentService;
    private final ManagerAccess managerAccess;

    public AssignmentController(AssignmentService assignmentService, ManagerAccess managerAccess) {
        this.assignmentService = assignmentService;
        this.managerAccess = managerAccess;
    }

    /** B-09 프로젝트별 투입 현황. current=false면 전체 이력 */
    @GetMapping("/projects/{projectId}/assignments")
    public ResponseEntity<ProjectAssignmentsResponse> list(@PathVariable String projectId,
                                                           @RequestParam(defaultValue = "true") boolean current) {
        managerAccess.requireManager();
        return ApiResponses.ok(assignmentService.list(projectId, current));
    }

    /** B-10 투입 등록 */
    @PostMapping("/projects/{projectId}/assignments")
    public ResponseEntity<Map<String, Long>> create(@PathVariable String projectId,
                                                    @Valid @RequestBody AssignmentRequest request) {
        managerAccess.requireManager();
        return ApiResponses.created(Map.of("assignmentId", assignmentService.create(projectId, request)));
    }

    /** B-11 투입 기간 수정 */
    @PatchMapping("/assignments/{assignmentId}")
    public ResponseEntity<Void> changePeriod(@PathVariable long assignmentId,
                                             @Valid @RequestBody AssignmentPeriodRequest request) {
        managerAccess.requireManager();
        assignmentService.changePeriod(assignmentId, request);
        return ApiResponses.noContent();
    }

    /** B-12 투입 취소 (시작 전만) */
    @DeleteMapping("/assignments/{assignmentId}")
    public ResponseEntity<Void> cancel(@PathVariable long assignmentId) {
        managerAccess.requireManager();
        assignmentService.cancel(assignmentId);
        return ApiResponses.noContent();
    }
}
