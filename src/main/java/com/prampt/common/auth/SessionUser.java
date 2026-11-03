package com.prampt.common.auth;

import com.prampt.common.code.CodeValues;
import java.io.Serializable;

/** 세션에 저장하는 로그인 사용자 (공통 약속: 세션에 employeeId, authLevel 저장). */
public record SessionUser(String employeeId, String employeeName, String authLevel) implements Serializable {
    public boolean isManager() {
        return CodeValues.MANAGER.equals(authLevel);
    }
}
