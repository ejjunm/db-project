package com.prampt.project;

import java.time.Clock;
import java.time.ZoneId;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * '오늘'은 DB SYSDATE가 아니라 이 Clock에서 받아 SQL 파라미터로 넘깁니다.
 * 테스트와 시연에서 날짜를 고정할 수 있게 하기 위함입니다. 팀 공통으로 쓰게 되면 common으로 옮깁니다.
 */
@Configuration
public class ProjectClockConfig {
    @Bean
    public Clock clock() {
        return Clock.system(ZoneId.of("Asia/Seoul"));
    }
}
