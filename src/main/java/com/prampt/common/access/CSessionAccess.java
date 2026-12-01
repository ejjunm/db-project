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
        if (user.authLevel() == null || !user.authLevel().matches(CodeValues.AUTH_LEVEL)) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
        return user.employeeId();
    }

    public static void require(HttpServletRequest request, boolean managerOnly) {
        if (managerOnly) require(request, CodeValues.MANAGER);
        else require(request, new String[0]);
    }

    /** roles가 비어 있으면 로그인만 확인 */
    public static void require(HttpServletRequest request, String... roles) {
        employeeId(request);
        if (roles.length > 0 && !LoginSession.current(request).orElseThrow().hasAnyRole(roles)) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
    }

    public static void require(HttpServletRequest request, CAccess access) {
        if (access.roles().length > 0) require(request, access.roles());
        else require(request, access.managerOnly());
    }
}
