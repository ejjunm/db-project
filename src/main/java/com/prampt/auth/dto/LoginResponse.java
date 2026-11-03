package com.prampt.auth.dto;

/** A-03 로그인 응답. 프론트는 이 값을 sessionStorage에 저장해 화면 표시에 사용. */
public record LoginResponse(String employeeId, String employeeName, String authLevel) {}
