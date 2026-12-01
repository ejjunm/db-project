package com.prampt.employee.dto;

import java.time.LocalDate;

/**
 * A-13 직원 검색 결과 한 줄. Skill Set은 상세(A-14)에서. hasAccount = 회원가입 완료 여부,
 * inviteExpiresAt = 미가입 직원의 초대 코드 만료일
 */
public record EmployeeSummary(String employeeId, String employeeName, String rrn, String finalEducation,
                              LocalDate hireDate, String jobGroup, String authLevel, String employmentStatus,
                              Integer totalCareerMonths, String totalCareer, String techGrade, boolean hasAccount,
                              LocalDate inviteExpiresAt) {
    public static EmployeeSummary of(EmployeeRow row, String maskedRrn) {
        return new EmployeeSummary(row.employeeId(), row.employeeName(), maskedRrn, row.finalEducation(),
            row.hireDate(), row.jobGroup(), row.authLevel(), row.employmentStatus(), row.totalCareerMonths(),
            TotalCareer.text(row.totalCareerMonths()), row.techGrade(), row.loginId() != null,
            row.inviteExpiresAt());
    }
}
