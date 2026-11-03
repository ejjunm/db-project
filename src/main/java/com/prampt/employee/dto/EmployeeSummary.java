package com.prampt.employee.dto;

import java.time.LocalDate;

/** A-13 직원 검색 결과 한 줄. Skill Set은 상세(A-14)에서. */
public record EmployeeSummary(String employeeId, String employeeName, String rrn, String finalEducation,
                              LocalDate hireDate, String jobGroup, String employmentStatus,
                              Integer totalCareerMonths, String totalCareer, String techGrade) {
    public static EmployeeSummary of(EmployeeRow row, String maskedRrn) {
        return new EmployeeSummary(row.employeeId(), row.employeeName(), maskedRrn, row.finalEducation(),
            row.hireDate(), row.jobGroup(), row.employmentStatus(), row.totalCareerMonths(),
            TotalCareer.text(row.totalCareerMonths()), row.techGrade());
    }
}
