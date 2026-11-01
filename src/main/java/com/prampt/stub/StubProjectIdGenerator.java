package com.prampt.stub;

import com.prampt.common.BusinessException;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/** 임시: A-공통4 채번 서비스가 나오기 전까지 IdCounter를 직접 잠그고 올립니다. */
@Profile("oracle")
@Component
public class StubProjectIdGenerator implements ProjectIdGenerator {
    // DB 스크립트는 'PRJ', 분담표는 '프로젝트'. 합의되면 맞춥니다.
    private static final String COUNTER_TYPE = "프로젝트";
    private static final int MAX_NO = 999;

    private final StubMapper mapper;

    public StubProjectIdGenerator(StubMapper mapper) { this.mapper = mapper; }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public String next(int startYear) {
        Integer lastNo = mapper.lockCounter(COUNTER_TYPE, startYear);
        if (lastNo == null) {
            mapper.insertCounter(COUNTER_TYPE, startYear);
            lastNo = 0;
        }
        if (lastNo >= MAX_NO) {
            throw new BusinessException("AS-17", HttpStatus.CONFLICT, "올해 부여할 수 있는 프로젝트번호를 모두 사용했습니다.");
        }
        mapper.increaseCounter(COUNTER_TYPE, startYear);
        return "P%d%03d".formatted(startYear, lastNo + 1);
    }
}
