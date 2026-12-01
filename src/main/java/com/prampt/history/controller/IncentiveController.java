package com.prampt.history.controller;

import com.prampt.common.access.CAccess;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.code.CodeValues;
import com.prampt.common.auth.SessionUser;
import com.prampt.history.dto.IncentiveDtos.Report;
import com.prampt.history.service.IncentiveService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 참여 이력")
public class IncentiveController {
    private final IncentiveService service;
    public IncentiveController(IncentiveService service) { this.service = service; }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR}) @GetMapping("/api/history/incentive")
    @Operation(summary = "C-18 인센티브 기초자료", description = "경영진·인사관리 (지급 근거 자료). from/to(YYYY-MM-DD)는 함께 지정하거나 모두 생략합니다. 선택 기간과 겹치는 투입과 그 직원·프로젝트의 유형별 평가 평균을 반환합니다. 평가일은 필터링하지 않습니다. 총 경력은 오늘 기준(A 공통 계산), 퇴직자는 null. 본인이 받은 평가는 제외하며 지급액은 계산하지 않습니다.")
    public Report report(@RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate from,
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate to,
            @LoginUser SessionUser user) {
        return service.report(from, to, user.employeeId());
    }
}
