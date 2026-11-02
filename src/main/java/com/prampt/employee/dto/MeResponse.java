package com.prampt.employee.dto;

import java.time.LocalDate;
import java.util.List;

/** A-05 내 정보. 주민번호는 마스킹 값만 (SER-008). 참여 이력은 C-15를 따로 호출. */
public record MeResponse(String employeeId, String loginId, String employeeName, String rrn,
                         String finalEducation, LocalDate hireDate, String jobGroup, String authLevel,
                         String techGrade, String employmentStatus, Integer totalCareerMonths,
                         String totalCareer, List<SkillItem> skills) {
    public static MeResponse of(EmployeeRow row, String maskedRrn, List<SkillItem> skills) {
        return new MeResponse(row.employeeId(), row.loginId(), row.employeeName(), maskedRrn,
            row.finalEducation(), row.hireDate(), row.jobGroup(), row.authLevel(), row.techGrade(),
            row.employmentStatus(), row.totalCareerMonths(), TotalCareer.text(row.totalCareerMonths()), skills);
    }
}
