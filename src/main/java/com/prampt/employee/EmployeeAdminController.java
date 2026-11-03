package com.prampt.employee;

import com.prampt.common.ApiResponses;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.auth.ManagerOnly;
import com.prampt.common.auth.SessionUser;
import com.prampt.employee.dto.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** 경영진 전용 직원 관리 (A-13 ~ A-18, SER-004·SER-005) */
@Tag(name = "A · 직원 관리 (경영진)")
@Profile("oracle")
@ManagerOnly
@RestController
@RequestMapping("/api/employees")
public class EmployeeAdminController {
    private final EmployeeAdminService service;

    public EmployeeAdminController(EmployeeAdminService service) { this.service = service; }

    @Operation(summary = "A-13 직원 검색",
        description = "조건은 모두 선택. 퇴직자 포함(총 경력은 null). 투입 등록용 직원 선택: jobGroup=개발&status=재직")
    @GetMapping
    public List<EmployeeSummary> search(@Valid EmployeeSearchCondition condition) {
        return service.search(condition);
    }

    @Operation(summary = "A-14 직원 상세", description = "기본정보 + 총 경력 + 경력 목록 + Skill Set")
    @GetMapping("/{employeeId}")
    public EmployeeDetail detail(@PathVariable String employeeId) {
        return service.detail(employeeId);
    }

    @Operation(summary = "A-15 인사정보 변경",
        description = "techGrade, rrn, hireDate, jobGroup 중 바꿀 것만. 직군 변경 시 남은 투입 409 DAR-008, "
            + "입사일자 변경 시 경력 409 DAR-003·투입 409 DAR-005, 주민번호 중복 409 DAR-002")
    @PatchMapping("/{employeeId}/hr")
    public ResponseEntity<Void> updateHr(@PathVariable String employeeId, @Valid @RequestBody HrUpdateRequest req) {
        service.updateHr(employeeId, req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-16 권한 변경", description = "일반직원/경영진. 본인 권한은 변경 불가 409")
    @PatchMapping("/{employeeId}/auth-level")
    public ResponseEntity<Void> updateAuthLevel(@LoginUser SessionUser user, @PathVariable String employeeId,
                                                @Valid @RequestBody AuthLevelRequest req) {
        service.updateAuthLevel(user.employeeId(), employeeId, req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-17 비밀번호 초기화", description = "임시 비밀번호를 이 응답에서 한 번만 보여 줌")
    @PostMapping("/{employeeId}/password-reset")
    public TempPasswordResponse resetPassword(@PathVariable String employeeId) {
        return service.resetPassword(employeeId);
    }

    @Operation(summary = "A-18 퇴직 처리·되돌리기",
        description = "재직/퇴직. 삭제하지 않음. 끝나지 않은 투입이 있으면 퇴직 409 DAR-008, 본인 퇴직 불가")
    @PatchMapping("/{employeeId}/status")
    public ResponseEntity<Void> updateStatus(@LoginUser SessionUser user, @PathVariable String employeeId,
                                             @Valid @RequestBody EmploymentStatusRequest req) {
        service.updateStatus(user.employeeId(), employeeId, req);
        return ApiResponses.noContent();
    }
}
