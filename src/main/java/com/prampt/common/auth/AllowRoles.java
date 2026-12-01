package com.prampt.common.auth;

import java.lang.annotation.*;

/**
 * 지정한 권한만 쓰는 API (A-공통2, SER-005). 메서드나 컨트롤러 클래스에 붙이고, 둘 다 있으면 메서드 쪽을 따릅니다.
 *
 *   @AllowRoles({CodeValues.MANAGER, CodeValues.HR})
 *   @PostMapping("/api/employees")
 *
 * 경영진만 쓰는 API는 {@link ManagerOnly}를 그대로 씁니다.
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface AllowRoles {
    String[] value();
}
