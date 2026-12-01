package com.prampt.employee.dto;

import com.prampt.career.dto.CareerItem;
import java.time.LocalDate;
import java.util.List;

/** A-14 직원 상세 = 기본정보 + 총 경력 + 경력 목록 + Skill Set (+ 미가입이면 초대 코드 만료일) */
public record EmployeeDetail(String employeeId, String loginId, String employeeName, String rrn,
                             String finalEducation, LocalDate hireDate, String jobGroup, String authLevel,
                             String techGrade, String employmentStatus, Integer totalCareerMonths,
                             String totalCareer, List<CareerItem> careers, List<SkillItem> skills,
                             LocalDate inviteExpiresAt) {
    public static EmployeeDetail of(EmployeeRow row, String maskedRrn, List<CareerItem> careers, List<SkillItem> skills) {
        return new EmployeeDetail(row.employeeId(), row.loginId(), row.employeeName(), maskedRrn,
            row.finalEducation(), row.hireDate(), row.jobGroup(), row.authLevel(), row.techGrade(),
            row.employmentStatus(), row.totalCareerMonths(), TotalCareer.text(row.totalCareerMonths()),
            careers, skills, row.inviteExpiresAt());
    }
}
