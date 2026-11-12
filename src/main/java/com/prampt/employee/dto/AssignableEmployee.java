package com.prampt.employee.dto;

import java.time.LocalDate;

/** 메서드 #1 결과. 투입 대상 확인 (DAR-008)과 입사일자 (DAR-005). assignable: 직군이 개발이고 재직 중이면 true */
public record AssignableEmployee(String employeeId, LocalDate hireDate, boolean assignable) {}
