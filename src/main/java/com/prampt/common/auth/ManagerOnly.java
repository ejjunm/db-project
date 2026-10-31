package com.prampt.common.auth;

import java.lang.annotation.*;

/**
 * 경영진 전용 API (A-공통2, SER-005). 메서드나 컨트롤러 클래스에 붙이면 경영진이 아닐 때 403.
 *
 *   @ManagerOnly
 *   @GetMapping("/api/projects")
 *   public List<...> list() { ... }
 */
@Target({ElementType.METHOD, ElementType.TYPE})
@Retention(RetentionPolicy.RUNTIME)
@Documented
public @interface ManagerOnly {}
