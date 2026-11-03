package com.prampt.skill.mapper;

import org.apache.ibatis.annotations.Mapper;
import com.prampt.skill.dto.SkillDto;
import java.util.List;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface SkillMapper {
    List<SkillDto> findAll(@Param("category") String category);
}
