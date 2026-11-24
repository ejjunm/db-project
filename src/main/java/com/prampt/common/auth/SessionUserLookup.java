package com.prampt.common.auth;

import java.util.Optional;

/** 세션 사용자의 지금 상태를 DB에서 읽습니다 (A-공통1). 구현은 AuthService (oracle 프로필). */
public interface SessionUserLookup {
    /** 재직 중이면 최신 이름·권한, 퇴직했거나 없는 직원이면 빈 값 */
    Optional<SessionUser> findActive(String employeeId);
}
