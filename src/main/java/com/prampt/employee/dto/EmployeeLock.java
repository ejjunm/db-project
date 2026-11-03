package com.prampt.employee.dto;

import java.time.LocalDate;

/** FOR UPDATE로 잠근 직원 행의 현재 값 (경력 쓰기, 비밀번호 변경, 인사정보 변경 전 확인용). */
public record EmployeeLock(String employeeId, LocalDate hireDate, String jobGroup,
                           String employmentStatus, String password) {}
