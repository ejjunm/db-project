package com.prampt.common.security;

import org.springframework.boot.context.properties.EnableConfigurationProperties;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;

/**
 * 보안 공통 빈 (A-공통3).
 * Spring Security 전체가 아니라 spring-security-crypto만 사용합니다 (공통 약속: 인증은 세션 + 인터셉터).
 *
 * 사용 예:
 *   passwordEncoder.encode(raw)          // Password 컬럼 저장 (60자)
 *   passwordEncoder.matches(raw, saved)  // 로그인, 현재 비밀번호 확인
 */
@Configuration
@EnableConfigurationProperties(CryptoProperties.class)
public class SecurityConfig {
    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }
}
