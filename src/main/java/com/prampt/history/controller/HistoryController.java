package com.prampt.history.controller;

import com.prampt.common.access.CAccess;
import com.prampt.common.access.CSessionAccess;
import com.prampt.common.code.CodeValues;
import com.prampt.history.dto.HistoryDto;
import com.prampt.history.service.HistoryService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.constraints.Pattern;
import java.time.LocalDate;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 참여 이력")
public class HistoryController {
    private final HistoryService service;
    public HistoryController(HistoryService service) { this.service = service; }

    @CAccess(managerOnly = false) @GetMapping("/api/history/me")
    @Operation(summary = "C-15 내 참여 이력", description = "직원번호는 요청값이 아닌 서버 세션에서 읽습니다.")
    public List<HistoryDto> mine(HttpServletRequest request) {
        return service.byEmployee(CSessionAccess.employeeId(request));
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR}) @GetMapping("/api/history/employees/{employeeId}")
    @Operation(summary = "C-16 직원별 참여 이력", description = "경영진·인사관리 조회 (개인별 경력관리). 퇴직자의 이력도 포함합니다.")
    public List<HistoryDto> employee(@PathVariable @Pattern(regexp = "[0-9]{8}") String employeeId) {
        return service.byEmployee(employeeId);
    }

    @CAccess @GetMapping("/api/history/assignments")
    @Operation(summary = "C-17 특정 시점 투입 조회", description = "경영진만 조회. 과거 또는 오늘(서버 날짜 기준)만 허용하며 미래 날짜는 400입니다. 투입 시작일·종료일 당일을 포함합니다.")
    public List<HistoryDto> onDate(@RequestParam @DateTimeFormat(iso = DateTimeFormat.ISO.DATE) LocalDate date) {
        return service.onDate(date);
    }
}
