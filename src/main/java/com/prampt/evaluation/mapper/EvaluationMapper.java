package com.prampt.evaluation.mapper;

import com.prampt.evaluation.dto.EvaluationDtos.*;
import java.util.List;
import org.apache.ibatis.annotations.Param;

public interface EvaluationMapper {
    List<Item> writtenBy(@Param("employeeId") String employeeId);
    List<Item> results(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                       @Param("type") String type, @Param("viewerId") String viewerId);
    List<Average> averages(@Param("employeeId") String employeeId, @Param("projectId") String projectId,
                           @Param("type") String type, @Param("viewerId") String viewerId);
    int countEmployee(@Param("employeeId") String employeeId);
    int countProject(@Param("projectId") String projectId);
    int countByProject(@Param("projectId") String projectId);
}
