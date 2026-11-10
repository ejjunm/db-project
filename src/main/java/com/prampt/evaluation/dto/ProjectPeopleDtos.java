package com.prampt.evaluation.dto;

import java.util.List;

public final class ProjectPeopleDtos {
    private ProjectPeopleDtos() {}
    public record RoleRow(String employeeId, String employeeName, String role) {}
    public record Member(String employeeId, String employeeName, List<String> roles) {}
    public record Contact(Long contactId, String contactName) {}
}
