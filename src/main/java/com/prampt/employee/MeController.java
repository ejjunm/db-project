package com.prampt.employee;

import com.prampt.common.ApiResponses;
import com.prampt.common.auth.LoginSession;
import com.prampt.common.auth.LoginUser;
import com.prampt.common.auth.SessionUser;
import com.prampt.employee.dto.*;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

/** 로그인한 본인 정보 (A-05 ~ A-07, A-11, A-12). 경력은 CareerController */
@Tag(name = "A · 내 정보")
@Profile("oracle")
@RestController
@RequestMapping("/api/me")
public class MeController {
    private final MeService meService;

    public MeController(MeService meService) { this.meService = meService; }

    @Operation(summary = "A-05 내 정보 조회", description = "주민번호는 마스킹, 총 경력은 개월 수와 표시 문자열. 참여 이력은 C-15")
    @GetMapping
    public MeResponse get(@LoginUser SessionUser user) {
        return meService.get(user.employeeId());
    }

    @Operation(summary = "A-06 내 정보 수정", description = "이름·학력만. 다른 필드를 보내면 400 (SER-003)")
    @PatchMapping
    public MeResponse update(@LoginUser SessionUser user, @Valid @RequestBody UpdateMeRequest req,
                             HttpServletRequest httpRequest) {
        MeResponse me = meService.update(user.employeeId(), req);
        LoginSession.refresh(httpRequest, new SessionUser(user.employeeId(), me.employeeName(), user.authLevel()));
        return me;
    }

    @Operation(summary = "A-07 비밀번호 변경", description = "현재 비밀번호가 틀리면 400 SER-002")
    @PatchMapping("/password")
    public ResponseEntity<Void> changePassword(@LoginUser SessionUser user, @Valid @RequestBody ChangePasswordRequest req) {
        meService.changePassword(user.employeeId(), req);
        return ApiResponses.noContent();
    }

    @Operation(summary = "A-11 Skill 추가", description = "이미 가진 기술 409, 없는 기술 404")
    @PostMapping("/skills")
    public ResponseEntity<Map<String, Long>> addSkill(@LoginUser SessionUser user, @Valid @RequestBody SkillRequest req) {
        meService.addSkill(user.employeeId(), req.skillId());
        return ApiResponses.created(Map.of("skillId", req.skillId()));
    }

    @Operation(summary = "A-12 Skill 삭제")
    @DeleteMapping("/skills/{skillId}")
    public ResponseEntity<Void> removeSkill(@LoginUser SessionUser user, @PathVariable long skillId) {
        meService.removeSkill(user.employeeId(), skillId);
        return ApiResponses.noContent();
    }
}
