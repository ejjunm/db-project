package com.prampt.common.auth;

import java.util.List;
import org.springdoc.core.utils.SpringDocUtils;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.Ordered;
import org.springframework.web.method.support.HandlerMethodArgumentResolver;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

/** 인터셉터 등록 (A-공통1, 2). 순서: 세션 최신화 → 로그인 확인 → 권한 확인. */
@Configuration
public class AuthWebConfig implements WebMvcConfigurer {
    static {
        // @LoginUser SessionUser 파라미터를 Swagger 요청 입력칸에서 숨김
        SpringDocUtils.getConfig().addAnnotationsToIgnore(LoginUser.class);
    }

    /** 로그인 없이 쓰는 경로. 로그아웃(/api/auth/logout)은 로그인 필요 (분담표 A-04). */
    public static final String[] PUBLIC_PATHS = {
        "/api/auth/signup",
        "/api/auth/signup/verify",
        "/api/auth/login",
        "/api/auth/login-id/check",
        "/api/common-check/**"          // C-공통 확인용 (api-check 프로필에서만 존재)
    };

    private final ObjectProvider<SessionUserLookup> sessionUserLookup;

    public AuthWebConfig(ObjectProvider<SessionUserLookup> sessionUserLookup) {
        this.sessionUserLookup = sessionUserLookup;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        // C 모듈의 권한 확인(CModuleConfiguration)보다도 먼저 실행해야 해서 가장 앞 순서
        registry.addInterceptor(new SessionRefreshInterceptor(sessionUserLookup))
            .order(Ordered.HIGHEST_PRECEDENCE)
            .addPathPatterns("/api/**")
            .excludePathPatterns(PUBLIC_PATHS);
        registry.addInterceptor(new LoginInterceptor())
            .order(1)
            .addPathPatterns("/api/**")
            .excludePathPatterns(PUBLIC_PATHS);
        registry.addInterceptor(new RoleInterceptor())
            .order(2)
            .addPathPatterns("/api/**");
    }

    @Override
    public void addArgumentResolvers(List<HandlerMethodArgumentResolver> resolvers) {
        resolvers.add(new LoginUserArgumentResolver());
    }
}
