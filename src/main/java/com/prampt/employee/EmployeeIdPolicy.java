package com.prampt.employee;

import com.prampt.common.BusinessException;
import org.springframework.http.HttpStatus;

/**
 * 직원번호 규칙: 입사연도 4자리 + 연도별 순번 4자리 (예: 20260001). 순번 0000은 없음.
 * 번호는 인사가 직원을 등록할 때 시스템이 발급하고(EmployeeIdService), 회원가입 때는 받은 번호를 입력합니다.
 * 이 클래스는 입력 형식만 검사합니다.
 */
public final class EmployeeIdPolicy {
    public static final String CODE = "SFR-001-03";
    private EmployeeIdPolicy() {}

    public static String validate(String employeeId) {
        String id = employeeId == null ? "" : employeeId.strip();
        if (!id.matches("\\d{8}") || id.endsWith("0000")) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST,
                "직원번호는 입사연도 4자리 + 순번 4자리(예: 20260001)입니다. 인사 담당자에게 받은 번호를 확인하세요.");
        }
        return id;
    }
}
