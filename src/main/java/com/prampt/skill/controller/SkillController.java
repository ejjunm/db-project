package com.prampt.skill.controller;

import com.prampt.common.ApiResponses;
import com.prampt.common.access.CAccess;
import com.prampt.common.access.CSessionAccess;
import com.prampt.common.code.CodeValues;
import com.prampt.skill.dto.SkillDto;
import com.prampt.skill.dto.SkillDtos.*;
import com.prampt.skill.mapper.SkillMapper;
import com.prampt.skill.service.SkillService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Pattern;
import java.util.List;
import java.util.Map;
import org.springframework.context.annotation.Profile;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 기술", description = "로그인 세션 필요. 직원은 새 기술을 요청하고, 인사관리·경영진이 승인·병합·반려합니다.")
public class SkillController {
    private final SkillMapper mapper;
    private final SkillService service;
    public SkillController(SkillMapper mapper, SkillService service) { this.mapper = mapper; this.service = service; }

    @CAccess(managerOnly = false)
    @Operation(summary = "C-01 기술 목록 조회", description = "승인된 기술만. 검토중 기술은 요청한 직원의 내 정보에만 보입니다.")
    @GetMapping("/api/skills")
    public List<SkillDto> list(@RequestParam(required = false)
            @Pattern(regexp = CodeValues.SKILL_CATEGORY) String category) {
        return mapper.findAll(category);
    }

    @CAccess(managerOnly = false)
    @Operation(summary = "C-02 새 기술 요청", description = "목록에 없는 기술을 요청하면 검토중으로 만들어 내 기술에 바로 추가합니다. "
        + "같은 이름(대소문자·공백 무시)이 있으면 그 기술을 연결(existing=true). 검토 대기 3건 초과·이미 등록 409 SFR-002-03")
    @PostMapping("/api/me/skills/requests")
    public ResponseEntity<RequestResult> request(@Valid @RequestBody SkillInput input, HttpServletRequest request) {
        return ApiResponses.created(service.request(CSessionAccess.employeeId(request), input));
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR})
    @Operation(summary = "C-03 기술 요청 검토 목록", description = "검토중 기술과 요청자, 함께 등록한 직원 수")
    @GetMapping("/api/skills/requests")
    public List<PendingSkill> pending() {
        return service.pending();
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR})
    @Operation(summary = "C-04 기술 직접 추가", description = "바로 승인 상태로 추가. 같은 이름 409")
    @PostMapping("/api/skills")
    public ResponseEntity<Map<String, Long>> create(@Valid @RequestBody SkillInput input) {
        return ApiResponses.created(Map.of("skillId", service.create(input)));
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR})
    @Operation(summary = "C-05 기술 수정·승인", description = "이름·분류를 다듬고 approve=true면 검토중 → 승인. 다른 기술과 이름이 같아지면 409(병합 사용)")
    @PatchMapping("/api/skills/{skillId}")
    public ResponseEntity<Void> review(@PathVariable long skillId, @Valid @RequestBody SkillReview input) {
        service.review(skillId, input);
        return ApiResponses.noContent();
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR})
    @Operation(summary = "C-06 기술 병합", description = "검토중 요청의 보유자를 승인된 대상 기술로 옮기고 요청을 삭제. movedCount = 새로 옮겨진 직원 수. 승인된 기술끼리 409")
    @PostMapping("/api/skills/{skillId}/merge")
    public Map<String, Integer> merge(@PathVariable long skillId, @Valid @RequestBody MergeInput input) {
        return Map.of("movedCount", service.merge(skillId, input));
    }

    @CAccess(roles = {CodeValues.MANAGER, CodeValues.HR})
    @Operation(summary = "C-07 기술 반려·삭제", description = "검토중이면 반려(요청자 연결도 삭제). 승인된 기술은 보유자가 없을 때만 삭제, 있으면 409")
    @DeleteMapping("/api/skills/{skillId}")
    public ResponseEntity<Void> delete(@PathVariable long skillId) {
        service.delete(skillId);
        return ApiResponses.noContent();
    }
}
