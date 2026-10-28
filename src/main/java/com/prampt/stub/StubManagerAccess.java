package com.prampt.stub;

import org.springframework.context.annotation.Profile;
import org.springframework.stereotype.Component;

/** 임시: A-공통1·2(로그인 세션, 경영진 확인)가 나오기 전까지 모든 요청을 경영진으로 봅니다. */
@Profile("oracle")
@Component
public class StubManagerAccess implements ManagerAccess {
    @Override
    public void requireManager() {}
}
