package com.prampt.employee.dto;

import java.time.LocalDate;

/** A-19 응답. 인사가 이 직원번호를 입사자에게 전달하면 입사자가 회원가입 */
public record RegisteredEmployee(String employeeId, String employeeName, LocalDate hireDate, String jobGroup) {}
