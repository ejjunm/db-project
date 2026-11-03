package com.prampt.common.auth;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpSession;
import java.util.Optional;

/**
 * 세션 읽기·쓰기를 한곳에서 합니다. 세션 키 이름을 여기저기 쓰지 않기 위함입니다.
 *
 *   로그인 성공(A-03):  LoginSession.login(request, new SessionUser(id, name, authLevel));
 *   로그아웃(A-04):     LoginSession.logout(request);
 *   컨트롤러에서 사용자: 파라미터에 @LoginUser SessionUser user
 */
public final class LoginSession {
    public static final String KEY = "LOGIN_USER";

    private LoginSession() {}

    public static void login(HttpServletRequest request, SessionUser user) {
        HttpSession old = request.getSession(false);
        if (old != null) old.invalidate();              // 세션 고정 공격 방지: 로그인할 때마다 새 세션
        request.getSession(true).setAttribute(KEY, user);
    }

    public static Optional<SessionUser> current(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session == null) return Optional.empty();
        return session.getAttribute(KEY) instanceof SessionUser user ? Optional.of(user) : Optional.empty();
    }

    /** 세션의 사용자 정보만 바꿈 (A-06에서 이름을 바꾼 뒤). 로그인 안 했으면 아무것도 안 함. */
    public static void refresh(HttpServletRequest request, SessionUser user) {
        HttpSession session = request.getSession(false);
        if (session != null) session.setAttribute(KEY, user);
    }

    public static void logout(HttpServletRequest request) {
        HttpSession session = request.getSession(false);
        if (session != null) session.invalidate();
    }
}
