package com.prampt.skill.controller;

import com.prampt.common.access.CAccess;
import com.prampt.skill.dto.SkillDto;
import com.prampt.skill.mapper.SkillMapper;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.constraints.Pattern;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.web.bind.annotation.*;

@RestController
@Profile("oracle")
@Tag(name = "C 기술", description = "로그인 세션 필요. 기술 등록·수정은 SQL 시연 범위입니다.")
public class SkillController {
    private final SkillMapper mapper;
    public SkillController(SkillMapper mapper) { this.mapper = mapper; }

    @CAccess(managerOnly = false)
    @Operation(summary = "C-01 기술 목록 조회")
    @GetMapping("/api/skills")
    public List<SkillDto> list(@RequestParam(required = false)
            @Pattern(regexp = com.prampt.common.code.CodeValues.SKILL_CATEGORY) String category) {
        return mapper.findAll(category);
    }
}
