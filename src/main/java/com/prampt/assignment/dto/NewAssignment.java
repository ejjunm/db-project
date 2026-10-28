package com.prampt.assignment.dto;

import java.time.LocalDate;

/** 투입 INSERT 파라미터. IDENTITY로 생성된 AssignmentID를 받아야 해서 record가 아닌 클래스입니다. */
public class NewAssignment {
    private Long assignmentId;
    private final String employeeId;
    private final String projectId;
    private final String role;
    private final LocalDate assignStartDate;
    private final LocalDate assignEndDate;

    public NewAssignment(String projectId, AssignmentRequest request) {
        this.projectId = projectId;
        this.employeeId = request.employeeId();
        this.role = request.role();
        this.assignStartDate = request.assignStartDate();
        this.assignEndDate = request.assignEndDate();
    }

    public Long getAssignmentId() { return assignmentId; }
    public void setAssignmentId(Long assignmentId) { this.assignmentId = assignmentId; }
    public String getEmployeeId() { return employeeId; }
    public String getProjectId() { return projectId; }
    public String getRole() { return role; }
    public LocalDate getAssignStartDate() { return assignStartDate; }
    public LocalDate getAssignEndDate() { return assignEndDate; }
}
