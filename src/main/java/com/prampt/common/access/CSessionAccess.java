package com.prampt.common.access;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;

public final class CSessionAccess {
    private CSessionAccess() {}

    public static String employeeId(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null || !(session.getAttribute("employeeId") instanceof String id)
                || !id.matches("[0-9]{8}")) {
            throw new BusinessException(ErrorCode.AUTH_REQUIRED);
        }
        Object level = session.getAttribute("authLevel");
        if (!"일반직원".equals(level) && !"경영진".equals(level)) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
        return id;
    }

    public static void require(HttpServletRequest request, boolean managerOnly) {
        employeeId(request);
        if (managerOnly && !"경영진".equals(request.getSession(false).getAttribute("authLevel"))) {
            throw new BusinessException(ErrorCode.ACCESS_DENIED);
        }
    }
}
