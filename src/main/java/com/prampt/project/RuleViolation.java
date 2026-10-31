package com.prampt.project;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import org.springframework.http.HttpStatus;

/** B 업무 규칙 위반. code에는 요구사항 ID(DAR-005 등)를 그대로 넣습니다. 투입 쪽도 이것을 씁니다. */
public final class RuleViolation {
    private RuleViolation() {}

    public static BusinessException conflict(String code, String message) {
        return new BusinessException(code, HttpStatus.CONFLICT, message);
    }
    public static BusinessException badRequest(String code, String message) {
        return new BusinessException(code, HttpStatus.BAD_REQUEST, message);
    }
    public static BusinessException notFound(String message) {
        return new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, message);
    }
}
