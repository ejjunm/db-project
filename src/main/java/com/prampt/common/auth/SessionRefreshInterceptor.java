package com.prampt.common.auth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.util.Optional;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;

/**
 * 세션 최신화 (A-공통1). 세션에는 로그인할 때의 권한이 들어 있어서, 그 뒤에 권한이 바뀌거나 퇴직해도
 * 로그아웃 전까지 예전 권한으로 요청할 수 있었습니다. 그래서 요청마다 DB의 지금 상태로 세션을 맞춥니다.
 *   - 퇴직(또는 없는 직원): 세션을 끝냄 → 뒤의 로그인 확인에서 401, 화면은 로그인으로 이동
 *   - 권한·이름이 바뀜: 세션 값을 바꿈 → 뒤의 경영진 확인이 바뀐 권한으로 판단
 * 다른 인터셉터보다 먼저 실행해야 합니다 ({@link AuthWebConfig}). DB가 없는 프로필에서는 아무것도 하지 않습니다.
 */
public class SessionRefreshInterceptor implements HandlerInterceptor {
    private final ObjectProvider<SessionUserLookup> lookup;

    public SessionRefreshInterceptor(ObjectProvider<SessionUserLookup> lookup) {
        this.lookup = lookup;
    }

    @Override
    public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod)) return true;
        Optional<SessionUser> user = LoginSession.current(request);
        SessionUserLookup source = lookup.getIfAvailable();
        if (user.isEmpty() || source == null) return true;

        Optional<SessionUser> latest = source.findActive(user.get().employeeId());
        if (latest.isEmpty()) {
            LoginSession.logout(request);
        } else if (!latest.get().equals(user.get())) {
            LoginSession.refresh(request, latest.get());
        }
        return true;
    }
}
