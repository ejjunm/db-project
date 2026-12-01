package com.prampt.employee;

import com.prampt.common.ApiResponses;
import com.prampt.common.auth.AllowRoles;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.code.CodeValues;
import com.prampt.employee.dto.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** 인사관리·경영진 직원 관리 (A-13 ~ A-20, SER-004·SER-005) */
@Tag(name = "A · 직원 관리 (인사관리·경영진)")
@Profile("oracle")
@AllowRoles({CodeValues.MANAGER, CodeValues.HR})
@RestController
@RequestMapping("/api/employees")
public class EmployeeAdminController {
    private final EmployeeAdminService service;

    public EmployeeAdminController(EmployeeAdminService service) { this.service = service; }

    @Operation(summary = "A-13 직원 검색",
        description = "조건은 모두 선택. 퇴직자 포함(총 경력은 null). 투입 등록용 직원 선택: jobGroup=개발&status=재직. "
            + "hasAccount=false: 직원번호만 발급되고 아직 가입하지 않은 직원")
    @GetMapping
    public List<EmployeeSummary> search(@Valid EmployeeSearchCondition condition) {
        return service.search(condition);
    }

    @Operation(summary = "A-19 직원 등록·직원번호 발급",
        description = "입사(예정)자의 이름·주민번호·학력·입사일·직군(·기술등급). 직원번호 = 입사연도 + 연도별 순번. "
            + "계정은 직원이 이 번호로 회원가입할 때 생김. 주민번호 중복 409 DAR-002, 입사일이 1년보다 뒤면 400")
    @PostMapping
    public ResponseEntity<RegisteredEmployee> register(@Valid @RequestBody RegisterEmployeeRequest req) {
        return ApiResponses.created(service.register(req));
    }

    @Operation(summary = "A-14 직원 상세", description = "기본정보 + 총 경력 + 경력 목록 + Skill Set")
    @GetMapping("/{employeeId}")
    public EmployeeDetail detail(@PathVariable String employeeId) {
        return service.detail(employeeId);
    }

    @Operation(summary = "A-20 직원 등록 취소", description = "아직 가입하지 않은 직원만. 가입한 직원 409(퇴직 처리), 연결된 데이터가 있으면 409")
    @DeleteMapping("/{employeeId}")
    public ResponseEntity<Void> cancelRegistration(@PathVariable String employeeId) {
        service.cancelRegistration(employeeId);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-15 인사정보 변경",
        description = "techGrade, rrn, hireDate, jobGroup 중 바꿀 것만. 직군 변경 시 남은 투입 409 DAR-008, "
            + "입사일자 변경 시 경력 409 DAR-003·투입 409 DAR-005, 주민번호 중복 409 DAR-002")
    @PatchMapping("/{employeeId}/hr")
    public ResponseEntity<Void> updateHr(@PathVariable String employeeId, @Valid @RequestBody HrUpdateRequest req) {
        service.updateHr(employeeId, req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-16 권한 변경",
        description = "일반직원/인사관리/경영진. 본인 권한 변경 불가 409, 경영진 권한 부여·회수는 경영진만 403, "
            + "인사관리는 경영관리 직군만 409")
    @PatchMapping("/{employeeId}/auth-level")
    public ResponseEntity<Void> updateAuthLevel(@LoginUser SessionUser user, @PathVariable String employeeId,
                                                @Valid @RequestBody AuthLevelRequest req) {
        service.updateAuthLevel(user, employeeId, req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-17 비밀번호 초기화",
        description = "임시 비밀번호를 이 응답에서 한 번만 보여 줌. 미가입 직원 409, 경영진 대상은 경영진만 403")
    @PostMapping("/{employeeId}/password-reset")
    public TempPasswordResponse resetPassword(@LoginUser SessionUser user, @PathVariable String employeeId) {
        return service.resetPassword(user, employeeId);
    }

    @Operation(summary = "A-18 퇴직 처리·되돌리기",
        description = "재직/퇴직. 삭제하지 않음. 끝나지 않은 투입이 있으면 퇴직 409 DAR-008, 본인 퇴직 불가, 경영진 대상은 경영진만 403")
    @PatchMapping("/{employeeId}/status")
    public ResponseEntity<Void> updateStatus(@LoginUser SessionUser user, @PathVariable String employeeId,
                                             @Valid @RequestBody EmploymentStatusRequest req) {
        service.updateStatus(user, employeeId, req);
        return ApiResponses.noContent();
    }
}
