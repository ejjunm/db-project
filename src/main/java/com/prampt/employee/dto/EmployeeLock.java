package com.prampt.employee.dto;

import java.time.LocalDate;

/**
 * FOR UPDATE로 잠근 직원 행의 현재 값 (경력 쓰기, 비밀번호 변경, 인사정보·권한·재직 변경 전 확인용).
 * password가 null이면 아직 계정이 없는 직원 (CK_Employee_Account).
 */
public record EmployeeLock(String employeeId, LocalDate hireDate, String jobGroup,
                           String employmentStatus, String password, String authLevel) {
    public boolean hasAccount() { return password != null; }
}
