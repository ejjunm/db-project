package com.prampt.employee.dto;

/** A-17 비밀번호 초기화 응답. 임시 비밀번호는 이 응답에서 한 번만 보여 줍니다 (PasswordPolicy.generateTemporary). */
public record TempPasswordResponse(String tempPassword) {}
