package com.prampt.common.access;

import java.lang.annotation.*;

/**
 * C API의 서버 세션 검증. 세션 생성은 A 담당 로그인에서 수행한다.
 * roles를 지정하면 그 권한만 허용하고, 지정하지 않으면 managerOnly(기본: 경영진만)를 따른다.
 */
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface CAccess {
    boolean managerOnly() default true;
    String[] roles() default {};
}
