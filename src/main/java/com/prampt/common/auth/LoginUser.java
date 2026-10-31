package com.prampt.common.auth;

import java.lang.annotation.*;

/**
 * 컨트롤러 파라미터에 붙이면 세션의 로그인 사용자가 들어옵니다. 로그인 안 했으면 401.
 *
 *   @GetMapping("/api/evaluations/me")
 *   public List<...> mine(@LoginUser SessionUser user) { ... user.employeeId() ... }
 *
 * Swagger에는 이 파라미터가 표시되지 않습니다 (@Parameter(hidden = true)).
 */
@Target(ElementType.PARAMETER)
@Retention(RetentionPolicy.RUNTIME)
@Documented
@io.swagger.v3.oas.annotations.Parameter(hidden = true)
public @interface LoginUser {}
