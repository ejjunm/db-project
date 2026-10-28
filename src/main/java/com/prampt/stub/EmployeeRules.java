package com.prampt.stub;

import java.time.LocalDate;
import java.util.Optional;

/** A 메서드 #1. 투입 대상 확인 (DAR-008)과 입사일자 (DAR-005). */
public interface EmployeeRules {
    Optional<AssignableEmployee> findForAssignment(String employeeId);

    /** assignable: 직군이 개발이고 재직 중이면 true */
    record AssignableEmployee(String employeeId, LocalDate hireDate, boolean assignable) {}
}
