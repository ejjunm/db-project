package com.prampt.assignment;

import com.prampt.assignment.dto.*;
import java.time.LocalDate;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

/** Participation과 Assignment를 함께 다룹니다. 둘 다 B가 쓰기 담당입니다. */
@Mapper
public interface AssignmentMapper {
    // 조회 (B-09)
    /** baseDate가 null이면 전체, 아니면 그날 투입 중인 것만 */
    List<AssignmentItem> findByProject(@Param("projectId") String projectId, @Param("baseDate") LocalDate baseDate);
    int countHeadcount(@Param("projectId") String projectId, @Param("baseDate") LocalDate baseDate);
    AssignmentRow findById(@Param("assignmentId") long assignmentId);

    // 규칙 검사 (B-10, B-11)
    int countOverlap(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                     @Param("role") String role, @Param("startDate") LocalDate startDate,
                     @Param("endDate") LocalDate endDate, @Param("excludeId") Long excludeId);
    int countOtherPm(@Param("projectId") String projectId, @Param("employeeId") String employeeId);
    int countByParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);

    // 쓰기 (B-10 ~ B-12)
    boolean existsParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    int insertParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    int deleteParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    int insertAssignment(NewAssignment assignment);
    int updatePeriod(@Param("assignmentId") long assignmentId, @Param("startDate") LocalDate startDate,
                     @Param("endDate") LocalDate endDate);
    int deleteById(@Param("assignmentId") long assignmentId);

    // B 메서드 (AssignmentRuleService). 참여자 확인(#6)은 existsParticipation을 같이 씁니다.
    boolean existsOpenAssignment(@Param("employeeId") String employeeId, @Param("today") LocalDate today);
    boolean existsAssignmentBefore(@Param("employeeId") String employeeId, @Param("date") LocalDate date);
    boolean isProjectManager(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
}
