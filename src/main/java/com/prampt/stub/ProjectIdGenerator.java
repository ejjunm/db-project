package com.prampt.stub;

/**
 * A-공통4 채번 서비스 (AS-17). P + 착수연도 4자리 + 연도별 순번 3자리를 돌려줍니다.
 * 프로젝트 INSERT와 같은 트랜잭션 안에서 호출해야 합니다.
 */
public interface ProjectIdGenerator {
    String next(int startYear);
}
