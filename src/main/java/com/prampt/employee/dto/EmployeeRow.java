package com.prampt.employee.dto;

import java.time.LocalDate;

/** EmployeeMapper.findRow/search 조회 결과 (DB 그대로). 주민번호는 암호문이라 응답 전에 마스킹합니다. */
public record EmployeeRow(String employeeId, String loginId, String employeeName, String rrnEncrypted,
                          String finalEducation, LocalDate hireDate, String jobGroup, String authLevel,
                          String techGrade, String employmentStatus, Integer totalCareerMonths) {}
