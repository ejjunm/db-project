package com.prampt.demo;

import com.prampt.PramptApplication;
import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.boot.SpringApplication;
import org.springframework.core.env.MapPropertySource;

/** 테스트 클래스패스로만 실행되는 로컬 Swagger 체험 서버. 배포 JAR에 포함되지 않는다. */
public class CDemoApplication {
    public static final String DATABASE_URL = "jdbc:h2:mem:c-swagger-demo;MODE=Oracle;DB_CLOSE_DELAY=-1";

    public static void main(String[] args) {
        SpringApplication app = new SpringApplication(PramptApplication.class, CDemoConfiguration.class);
        app.setAdditionalProfiles("oracle", "api-check", "c-demo");
        app.addInitializers(context -> context.getEnvironment().getPropertySources()
                .addFirst(new MapPropertySource("c-demo-isolated-settings", isolatedSettings())));
        app.run(args);
    }

    static Map<String, Object> isolatedSettings() {
        Map<String, Object> settings = new LinkedHashMap<>();
        settings.put("server.address", "127.0.0.1");
        settings.put("server.port", "8081");
        settings.put("server.servlet.session.cookie.name", "C_DEMO_SESSION");
        settings.put("server.servlet.session.cookie.same-site", "strict");
        settings.put("spring.autoconfigure.exclude", "");
        settings.put("spring.datasource.type", "com.zaxxer.hikari.HikariDataSource");
        settings.put("spring.datasource.url", DATABASE_URL);
        settings.put("spring.datasource.driver-class-name", "org.h2.Driver");
        settings.put("spring.datasource.username", "sa");
        settings.put("spring.datasource.password", "");
        settings.put("spring.datasource.hikari.jdbc-url", DATABASE_URL);
        settings.put("spring.datasource.hikari.username", "sa");
        settings.put("spring.datasource.hikari.password", "");
        settings.put("spring.datasource.hikari.driver-class-name", "org.h2.Driver");
        settings.put("spring.sql.init.mode", "always");
        settings.put("spring.sql.init.schema-locations", "classpath:c-module/schema.sql");
        settings.put("spring.sql.init.data-locations", "classpath:c-module/data.sql,classpath:c-module/evaluation-demo.sql");
        settings.put("springdoc.swagger-ui.tags-sorter", "alpha");
        settings.put("springdoc.swagger-ui.operations-sorter", "alpha");
        return settings;
    }
}
