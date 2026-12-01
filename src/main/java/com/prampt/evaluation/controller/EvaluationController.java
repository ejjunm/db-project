package com.prampt.evaluation.controller;

import com.prampt.common.ApiResponses;
import com.prampt.common.access.CAccess;
import com.prampt.common.access.CSessionAccess;
import com.prampt.common.code.CodeValues;
import com.prampt.evaluation.dto.EvaluationDtos.*;
import com.prampt.evaluation.service.EvaluationService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.constraints.Pattern;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 평가 조회")
public class EvaluationController {
    private final EvaluationService service;
    public EvaluationController(EvaluationService service) { this.service = service; }

    @CAccess(managerOnly = false) @GetMapping("/api/evaluations/me")
    @Operation(summary = "C-13 내가 작성·입력한 평가", description = "본인이 평가자 또는 입력자인 평가 중 본인이 피평가자인 평가는 제외합니다. 경영진도 동일하게 적용됩니다.")
    public List<Item> mine(HttpServletRequest request) {
        return service.writtenBy(CSessionAccess.employeeId(request));
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR}) @GetMapping("/api/evaluations")
    @Operation(summary = "C-14 평가 결과", description = "경영진·인사관리 조회 (인사고과 근거 자료). employeeId 또는 projectId가 필요하며 둘 다 지정하면 교집합입니다. 본인이 받은 평가는 평균에서도 제외합니다.")
    public Results results(@RequestParam(required = false) @Pattern(regexp = "[0-9]{8}") String employeeId,
            @RequestParam(required = false) @Pattern(regexp = "P[0-9]{7}") String projectId,
            @RequestParam(required = false) @Pattern(regexp = "고객|PM|동료") String type,
            HttpServletRequest request) {
        return service.results(employeeId, projectId, type, CSessionAccess.employeeId(request));
    }

    @CAccess @DeleteMapping("/api/evaluations/{evaluationId}")
    @Operation(summary = "C-14 평가 삭제", description = "경영진만 사용. 잘못 등록된 평가를 지우면 평가 결과 목록과 평균에서 함께 빠집니다. 본인이 받은 평가는 조회와 같은 이유로 삭제할 수 없습니다(404).")
    public ResponseEntity<Void> delete(@PathVariable long evaluationId, HttpServletRequest request) {
        service.delete(evaluationId, CSessionAccess.employeeId(request));
        return ApiResponses.noContent();
    }
}
