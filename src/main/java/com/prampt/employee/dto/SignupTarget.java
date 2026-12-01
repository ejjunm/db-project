package com.prampt.employee.dto;

import java.time.LocalDate;

/**
 * 회원가입 본인 확인용 (A-01). 인사가 발급한 초대 코드 해시·만료일과 입력값을 비교합니다.
 * hasAccount = LoginID 있음
 */
public record SignupTarget(String employeeId, String employeeName, String inviteCodeHash, LocalDate inviteExpiresAt,
                           LocalDate hireDate, String jobGroup, String employmentStatus, boolean hasAccount) {}
