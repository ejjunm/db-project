package com.prampt.skill.mapper;

import com.prampt.skill.dto.SkillDto;
import java.util.List;
import org.apache.ibatis.annotations.Param;

public interface SkillMapper {
    List<SkillDto> findAll(@Param("category") String category);
}
