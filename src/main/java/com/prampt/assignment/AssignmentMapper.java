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
    /** 목록과 오늘 투입 인원 수를 한 번에. current가 true면 오늘 투입 중인 것만 */
    List<AssignmentListRow> findByProject(@Param("projectId") String projectId, @Param("today") LocalDate today,
                                          @Param("current") boolean current);
    AssignmentRow findById(@Param("assignmentId") long assignmentId);

    // 규칙 검사 (B-10, B-11): 기간 겹침과 다른 PM을 한 번에
    AssignmentRuleCheck checkRules(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                                   @Param("role") String role, @Param("startDate") LocalDate startDate,
                                   @Param("endDate") LocalDate endDate, @Param("excludeId") Long excludeId,
                                   @Param("checkPm") boolean checkPm);

    // 쓰기 (B-10 ~ B-12)
    /** 참여가 없을 때만 넣음 (MERGE). 이미 있으면 0행 */
    int mergeParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    /** 투입이 하나도 남지 않았을 때만 참여 삭제. 남아 있으면 0행 */
    int deleteParticipationIfEmpty(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    int insertAssignment(NewAssignment assignment);
    int updatePeriod(@Param("assignmentId") long assignmentId, @Param("startDate") LocalDate startDate,
                     @Param("endDate") LocalDate endDate);
    int deleteById(@Param("assignmentId") long assignmentId);

    // B 메서드 (AssignmentRuleService)
    boolean existsParticipation(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
    boolean existsOpenAssignment(@Param("employeeId") String employeeId, @Param("today") LocalDate today);
    boolean existsAssignmentBefore(@Param("employeeId") String employeeId, @Param("date") LocalDate date);
    boolean isProjectManager(@Param("employeeId") String employeeId, @Param("projectId") String projectId);
}
