package com.prampt.auth.dto;

import jakarta.validation.constraints.NotBlank;

/** A-03 로그인 요청. loginId = 이메일 (서비스에서 EmailPolicy.normalize로 소문자 정리 후 조회). */
public record LoginRequest(@NotBlank String loginId, @NotBlank String password) {}
