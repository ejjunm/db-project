package com.prampt.employee.dto;

/** 로그인 확인용 조회 결과 (A-03). password는 bcrypt 해시이며 서버 밖으로 내보내지 않습니다. */
public record LoginAccount(String employeeId, String employeeName, String password,
                           String authLevel, String employmentStatus) {}
