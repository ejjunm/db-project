package com.prampt.skill.mapper;

import org.apache.ibatis.annotations.Mapper;
import com.prampt.skill.dto.SkillDto;
import com.prampt.skill.dto.SkillDtos.*;
import java.util.List;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface SkillMapper {
    /** 승인된 기술만 (검토중은 요청한 직원 본인 프로필에만 보임) */
    List<SkillDto> findAll(@Param("category") String category);

    /** 대소문자·공백을 무시하고 같은 이름 (UQ_Skill_NormName 인덱스 사용) */
    SkillRow findByNormName(@Param("skillName") String skillName);
    SkillRow lock(@Param("skillId") long skillId);
    int countPendingRequestedBy(@Param("employeeId") String employeeId);
    int countHolders(@Param("skillId") long skillId);
    List<PendingSkill> findPending();

    int insert(SkillWrite value);
    int update(@Param("skillId") long skillId, @Param("skillName") String skillName,
               @Param("category") String category, @Param("status") String status);
    int delete(@Param("skillId") long skillId);

    /** 이미 가진 직원이면 PK_EmployeeSkill 위반 */
    int linkEmployee(@Param("employeeId") String employeeId, @Param("skillId") long skillId);
    /** 병합: source 보유자를 target으로 옮김 (이미 target을 가진 직원은 건너뜀) */
    int copyHolders(@Param("sourceId") long sourceId, @Param("targetId") long targetId);
    int deleteHolders(@Param("skillId") long skillId);
}
