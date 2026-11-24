package com.prampt.evaluation.mapper;

import org.apache.ibatis.annotations.Mapper;
import com.prampt.evaluation.dto.EvaluationDtos.*;
import java.util.List;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface EvaluationMapper {
    int countSource(com.prampt.evaluation.dto.EvaluationWrite row);
    int insert(com.prampt.evaluation.dto.EvaluationWrite row);
    int deleteById(@Param("evaluationId") long evaluationId, @Param("viewerId") String viewerId);
    List<Item> writtenBy(@Param("employeeId") String employeeId);
    List<Item> results(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                       @Param("type") String type, @Param("viewerId") String viewerId);
    List<Average> averages(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                           @Param("type") String type, @Param("viewerId") String viewerId);
    int countEmployee(@Param("employeeId") String employeeId);
    int countProject(@Param("projectId") String projectId);
    int countByProject(@Param("projectId") String projectId);
    int countCustomerEvaluationOutsideCustomer(@Param("projectId") String projectId, @Param("customerId") long customerId);
}
