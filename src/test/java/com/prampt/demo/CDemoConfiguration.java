package com.prampt.demo;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;

@TestConfiguration(proxyBeanMethods = false)
@Profile("c-demo")
public class CDemoConfiguration {
    @Bean
    CDemoSessionController demoSessionController(Environment environment) {
        requireIsolatedDatabase(environment);
        return new CDemoSessionController();
    }

    static void requireIsolatedDatabase(Environment environment) {
        if (!CDemoApplication.DATABASE_URL.equals(environment.getProperty("spring.datasource.url"))
                || !CDemoApplication.DATABASE_URL.equals(environment.getProperty("spring.datasource.hikari.jdbc-url"))
                || !"127.0.0.1".equals(environment.getProperty("server.address"))) {
            throw new IllegalStateException("C demo requires its fixed in-memory database and loopback binding");
        }
    }

    @Bean
    OpenAPI demoOpenAPI() {
        return new OpenAPI().info(new Info().title("C 기능 체험 — 임시 데이터")
                .version("local-demo")
                .description("먼저 '00 테스트 세션'에서 MANAGER 또는 EMPLOYEE를 선택하세요. "
                        + "Oracle 없이 테스트용 메모리 DB로 실행하며, 서버를 다시 시작하면 데이터가 초기화됩니다. "
                        + "테스트 계정 전환 기능은 src/test에만 존재하고 실제 로그인 기능은 아닙니다."));
    }
}
