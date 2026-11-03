package com.prampt.project;

import com.prampt.project.dto.*;
import java.time.LocalDate;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface ProjectMapper {
    // 조회 (B-01, B-02)
    List<ProjectSummary> search(@Param("cond") ProjectSearchCondition cond, @Param("today") LocalDate today);
    List<StatusCount> countByStatus(@Param("today") LocalDate today);
    ProjectSummary findById(@Param("projectId") String projectId, @Param("today") LocalDate today);

    ProjectRow findRow(@Param("projectId") String projectId);
    /** 같은 프로젝트의 투입·일자 쓰기를 직렬화합니다 (DAR-006·007 동시 등록 방지). 투입 쪽도 이것을 씁니다. */
    ProjectRow lockRow(@Param("projectId") String projectId);
    /** 투입이 속한 프로젝트를 잠금. 투입을 먼저 읽지 않고 바로 잠그기 위함 (B-11, B-12). 투입이 없으면 null */
    ProjectRow lockRowByAssignment(@Param("assignmentId") long assignmentId);

    // 쓰기 (B-03 ~ B-08)
    int insert(@Param("projectId") String projectId, @Param("req") ProjectRequest request);
    int update(@Param("projectId") String projectId, @Param("req") ProjectRequest request);
    int updateSuspendDate(@Param("projectId") String projectId, @Param("suspendDate") LocalDate suspendDate);
    int delete(@Param("projectId") String projectId);

    // 프로젝트 단위로 투입·참여를 다루는 SQL (B-04 기간 검사, B-05 등록 취소, B-06·07 중단 정리)
    boolean existsAssignmentsOutside(@Param("projectId") String projectId, @Param("startDate") LocalDate startDate,
                                     @Param("actualEndDate") LocalDate actualEndDate);
    int deleteAssignments(@Param("projectId") String projectId);
    int deleteParticipations(@Param("projectId") String projectId);
    int deleteAssignmentsStartingAfter(@Param("projectId") String projectId, @Param("date") LocalDate date);
    int trimAssignmentsEndingAfter(@Param("projectId") String projectId, @Param("date") LocalDate date);
    int deleteEmptyParticipations(@Param("projectId") String projectId);

    // B 메서드 (ProjectRuleService)
    boolean isCustomerContact(@Param("projectId") String projectId, @Param("contactId") long contactId);
    LocalDate findActualEndDate(@Param("projectId") String projectId);
}
