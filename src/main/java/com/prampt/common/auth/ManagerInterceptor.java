package com.prampt.common.auth;

import com.prampt.common.BusinessException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

/** 경영진 권한 확인 (A-공통2, SER-005). {@link ManagerOnly}가 붙은 API에서 경영진이 아니면 403. */
public class ManagerInterceptor implements HandlerInterceptor {
    public static final String CODE = "SER-005";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod method)) return true;
        boolean managerOnly = method.hasMethodAnnotation(ManagerOnly.class)
            || method.getBeanType().isAnnotationPresent(ManagerOnly.class);
        if (!managerOnly) return true;

        SessionUser user = LoginSession.current(request).orElseThrow(() ->
            new BusinessException(LoginInterceptor.CODE, HttpStatus.UNAUTHORIZED, "로그인이 필요합니다."));
        if (!user.isManager()) {
            throw new BusinessException(CODE, HttpStatus.FORBIDDEN, "경영진만 사용할 수 있습니다.");
        }
        return true;
    }
}
