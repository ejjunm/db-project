package com.prampt.common.auth;

import com.prampt.common.BusinessException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.http.HttpStatus;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 로그인 확인 (A-공통1). /api/** 중 로그인 없이 쓰는 경로({@link AuthWebConfig#PUBLIC_PATHS})를 뺀 모든 요청에서
 * 세션을 확인하고, 없으면 401. 프론트는 401을 받으면 로그인 화면으로 보냅니다.
 */
public class LoginInterceptor implements HandlerInterceptor {
    public static final String CODE = "SER-001";

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if ("OPTIONS".equalsIgnoreCase(request.getMethod())) return true;   // CORS 사전 요청
        if (!(handler instanceof HandlerMethod)) return true;               // 없는 경로는 401이 아니라 그대로 404
        if (LoginSession.current(request).isEmpty()) {
            throw new BusinessException(CODE, HttpStatus.UNAUTHORIZED, "로그인이 필요합니다.");
        }
        return true;
    }
}
