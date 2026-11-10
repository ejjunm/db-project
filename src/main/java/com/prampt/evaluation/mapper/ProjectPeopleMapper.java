package com.prampt.evaluation.mapper;

import com.prampt.evaluation.dto.ProjectPeopleDtos.*;
import java.util.List;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface ProjectPeopleMapper {
    List<RoleRow> members(@Param("projectId") String projectId);
    List<Contact> contacts(@Param("projectId") String projectId);
}
