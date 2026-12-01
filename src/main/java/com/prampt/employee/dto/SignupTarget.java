package com.prampt.employee.dto;

import java.time.LocalDate;

/** 회원가입 본인 확인용 (A-01). 인사가 등록한 이름·주민번호 해시와 입력값을 비교합니다. hasAccount = LoginID 있음 */
public record SignupTarget(String employeeId, String employeeName, String rrnHash, LocalDate hireDate,
                           String jobGroup, String employmentStatus, boolean hasAccount) {}
