package com.prampt.evaluation.service;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.common.auth.SessionUser;
import com.prampt.evaluation.dto.ProjectPeopleDtos.*;
import com.prampt.evaluation.mapper.ProjectPeopleMapper;
import com.prampt.project.ProjectRuleService;
import java.util.*;
import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class ProjectPeopleService {
    private final ProjectPeopleMapper mapper;
    private final ProjectRuleService projects;
    private final AssignmentRuleService assignments;
    public ProjectPeopleService(ProjectPeopleMapper mapper, ProjectRuleService projects, AssignmentRuleService assignments) {
        this.mapper = mapper; this.projects = projects; this.assignments = assignments;
    }

    public List<Member> members(String projectId, SessionUser viewer) {
        requireProject(projectId);
        if (!viewer.isManager() && !assignments.isParticipant(viewer.employeeId(), projectId))
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        Map<String, Member> members = new LinkedHashMap<>();
        for (RoleRow row : mapper.members(projectId)) {
            Member member = members.computeIfAbsent(row.employeeId(),
                    id -> new Member(id, row.employeeName(), new ArrayList<>()));
            if (row.role() != null) member.roles().add(row.role());
        }
        return List.copyOf(members.values());
    }

    public List<Contact> contacts(String projectId, String viewerId) {
        requireProject(projectId);
        if (!assignments.isProjectManager(viewerId, projectId))
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        return mapper.contacts(projectId);
    }

    private void requireProject(String projectId) {
        if (projects.findActualEndDate(projectId).isEmpty()) throw new BusinessException(ErrorCode.NOT_FOUND);
    }
}
