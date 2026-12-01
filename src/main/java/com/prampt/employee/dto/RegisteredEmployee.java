package com.prampt.employee.dto;

import java.time.LocalDate;

/**
 * A-19 응답. 인사가 직원번호와 초대 코드를 입사자에게 전달하면 입사자가 회원가입.
 * 초대 코드 원문은 이 응답에서 한 번만 보여 줌 (DB에는 해시만)
 */
public record RegisteredEmployee(String employeeId, String employeeName, LocalDate hireDate, String jobGroup,
                                 String inviteCode, LocalDate inviteExpiresAt) {}
