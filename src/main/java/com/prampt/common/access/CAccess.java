package com.prampt.common.access;

import java.lang.annotation.*;

/** C API의 서버 세션 검증. 세션 생성은 A 담당 로그인에서 수행한다. */
@Retention(RetentionPolicy.RUNTIME)
@Target(ElementType.METHOD)
public @interface CAccess {
    boolean managerOnly() default true;
}
