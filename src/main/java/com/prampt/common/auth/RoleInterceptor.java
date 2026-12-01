package com.prampt.common.auth;

import com.prampt.common.BusinessException;
import com.prampt.common.code.CodeValues;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Optional;
import org.springframework.http.HttpStatus;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 권한 확인 (A-공통2, SER-005). {@link AllowRoles} 또는 {@link ManagerOnly}가 붙은 API에서
 * 세션 사용자의 권한이 목록에 없으면 403. 메서드에 붙은 것이 클래스에 붙은 것보다 우선합니다.
 */
public class RoleInterceptor implements HandlerInterceptor {
    public static final String CODE = "SER-005";
    private static final String[] MANAGER_ONLY = {CodeValues.MANAGER};

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod method)) return true;
        Optional<String[]> roles = rolesOf(method);
        if (roles.isEmpty()) return true;

        SessionUser user = LoginSession.current(request).orElseThrow(() ->
            new BusinessException(LoginInterceptor.CODE, HttpStatus.UNAUTHORIZED, "로그인이 필요합니다."));
        if (!user.hasAnyRole(roles.get())) {
            throw new BusinessException(CODE, HttpStatus.FORBIDDEN, String.join("·", roles.get()) + "만 사용할 수 있습니다.");
        }
        return true;
    }

    static Optional<String[]> rolesOf(HandlerMethod method) {
        AllowRoles allow = method.getMethodAnnotation(AllowRoles.class);
        if (allow != null) return Optional.of(allow.value());
        if (method.hasMethodAnnotation(ManagerOnly.class)) return Optional.of(MANAGER_ONLY);
        Class<?> type = method.getBeanType();
        allow = type.getAnnotation(AllowRoles.class);
        if (allow != null) return Optional.of(allow.value());
        if (type.isAnnotationPresent(ManagerOnly.class)) return Optional.of(MANAGER_ONLY);
        return Optional.empty();
    }
}
