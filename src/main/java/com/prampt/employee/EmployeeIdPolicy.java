package com.prampt.employee;

import com.prampt.common.BusinessException;
import java.time.LocalDate;
import org.springframework.http.HttpStatus;

/**
 * 직원번호 규칙 (팀 결정 2026-10-29: 인사팀이 규칙대로 발급한 번호를 회원가입 때 입력).
 * 규칙: 입사연도 4자리 + 연도별 순번 4자리 (예: 20260001). 순번 0000은 없음.
 * 시스템은 규칙 준수(형식, 입사연도 일치)만 검사하고, 중복은 PK 제약으로 409.
 * ⚠️ 규칙이 바뀌면 이 파일만 고치면 됩니다.
 */
public final class EmployeeIdPolicy {
    public static final String CODE = "SFR-001-03";
    private EmployeeIdPolicy() {}

    public static String validate(String employeeId, LocalDate hireDate) {
        String id = employeeId == null ? "" : employeeId.strip();
        if (!id.matches("\\d{8}") || id.endsWith("0000")) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST,
                "직원번호는 입사연도 4자리 + 순번 4자리(예: 20260001)로 입력하세요.");
        }
        if (hireDate != null && Integer.parseInt(id.substring(0, 4)) != hireDate.getYear()) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST,
                "직원번호 앞 4자리는 입사연도(" + hireDate.getYear() + ")와 같아야 합니다.");
        }
        return id;
    }
}
