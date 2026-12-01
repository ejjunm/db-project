package com.prampt.auth.dto;

import java.time.LocalDate;

/** 본인 확인 성공 시 가입 화면에 보여 줄 인사 등록 정보 (주민번호는 돌려주지 않음) */
public record SignupVerifyResponse(String employeeId, String employeeName, LocalDate hireDate, String jobGroup) {}
