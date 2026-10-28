package com.prampt.stub;

/** A-공통2 경영진 권한 확인 (SER-005). 경영진이 아니면 403 BusinessException을 던집니다. */
public interface ManagerAccess {
    void requireManager();
}
