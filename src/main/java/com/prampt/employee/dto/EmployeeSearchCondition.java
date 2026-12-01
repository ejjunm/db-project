package com.prampt.employee.dto;

import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.Pattern;

/**
 * A-13 검색 조건. 모두 선택 입력 (쿼리 파라미터). status = 재직/퇴직.
 * hasAccount = false면 사번만 발급되고 아직 회원가입하지 않은 직원 (인사가 사번을 전달할 대상)
 */
public record EmployeeSearchCondition(
    String employeeName,
    @Pattern(regexp = CodeValues.JOB_GROUP) String jobGroup,
    Long skillId,
    @Pattern(regexp = CodeValues.TECH_GRADE) String techGrade,
    @Pattern(regexp = CodeValues.EMPLOYMENT_STATUS) String status,
    @Pattern(regexp = CodeValues.AUTH_LEVEL) String authLevel,
    Boolean hasAccount
) {}
