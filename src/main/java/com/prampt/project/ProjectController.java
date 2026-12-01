package com.prampt.project;

import com.prampt.common.ApiResponses;
import com.prampt.common.auth.AllowRoles;
import com.prampt.common.auth.ManagerOnly;
import com.prampt.common.code.CodeValues;
import com.prampt.project.dto.*;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** B-01 ~ B-08. 경영진 전용 (SER-005). 목록 조회만 인사관리도 가능 */
@Profile("oracle")
@ManagerOnly
@RestController
@RequestMapping("/api/projects")
public class ProjectController {
    private final ProjectService projectService;
    private final SuspensionService suspensionService;

    public ProjectController(ProjectService projectService, SuspensionService suspensionService) {
        this.projectService = projectService;
        this.suspensionService = suspensionService;
    }

    /** B-01 프로젝트 목록. status: PLANNED / IN_PROGRESS / COMPLETED / SUSPENDED. 인사도 평가 결과 조회 조건으로 읽음 */
    @AllowRoles({CodeValues.MANAGER, CodeValues.HR})
    @GetMapping
    public ResponseEntity<ProjectListResponse> search(ProjectSearchCondition condition) {
        return ApiResponses.ok(projectService.search(condition));
    }

    /** B-02 프로젝트 상세 */
    @GetMapping("/{projectId}")
    public ResponseEntity<ProjectDetail> get(@PathVariable String projectId) {
        return ApiResponses.ok(projectService.get(projectId));
    }

    /** B-03 프로젝트 등록 */
    @PostMapping
    public ResponseEntity<Map<String, String>> create(@Valid @RequestBody ProjectRequest request) {
        return ApiResponses.created(Map.of("projectId", projectService.create(request)));
    }

    /** B-04 프로젝트 수정 */
    @PutMapping("/{projectId}")
    public ResponseEntity<Void> update(@PathVariable String projectId, @Valid @RequestBody ProjectRequest request) {
        projectService.update(projectId, request);
        return ApiResponses.noContent();
    }

    /** B-05 프로젝트 등록 취소 (착수 전만) */
    @DeleteMapping("/{projectId}")
    public ResponseEntity<Void> cancel(@PathVariable String projectId) {
        projectService.cancel(projectId);
        return ApiResponses.noContent();
    }

    /** B-06 중단 처리 */
    @PostMapping("/{projectId}/suspension")
    public ResponseEntity<Void> suspend(@PathVariable String projectId,
                                        @Valid @RequestBody SuspensionRequest request) {
        suspensionService.suspend(projectId, request.suspendDate());
        return ApiResponses.noContent();
    }

    /** B-07 중단일자 수정 */
    @PatchMapping("/{projectId}/suspension")
    public ResponseEntity<Void> changeSuspendDate(@PathVariable String projectId,
                                                  @Valid @RequestBody SuspensionRequest request) {
        suspensionService.changeSuspendDate(projectId, request.suspendDate());
        return ApiResponses.noContent();
    }

    /** B-08 중단 취소 */
    @DeleteMapping("/{projectId}/suspension")
    public ResponseEntity<Void> cancelSuspension(@PathVariable String projectId) {
        suspensionService.cancel(projectId);
        return ApiResponses.noContent();
    }
}
