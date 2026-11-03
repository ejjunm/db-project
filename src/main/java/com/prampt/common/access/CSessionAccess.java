package com.prampt.common.access;

import com.prampt.common.auth.LoginSession;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.code.CodeValues;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import jakarta.servlet.http.HttpServletRequest;

public final class CSessionAccess {
    private CSessionAccess() {}

    /** A 로그인이 저장한 세션 사용자(LoginSession)를 읽는다. 없으면 401, 권한 값이 이상하면 403. */
    public static String employeeId(HttpServletRequest request) {
        SessionUser user = LoginSession.current(request)
            .orElseThrow(() -> new BusinessException(ErrorCode.AUTH_REQUIRED));
        if (user.employeeId() == null || !user.employeeId().matches("[0-9]{8}")) {
            throw new BusinessException(ErrorCode.AUTH_REQUIRED);
        }
        if (!CodeValues.EMPLOYEE.equals(user.authLevel()) && !CodeValues.MANAGER.equals(user.authLevel())) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
        return user.employeeId();
    }

    public static void require(HttpServletRequest request, boolean managerOnly) {
        employeeId(request);
        if (managerOnly && !LoginSession.current(request).orElseThrow().isManager()) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
    }
}
