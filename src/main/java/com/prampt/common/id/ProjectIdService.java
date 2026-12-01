package com.prampt.common.id;

import com.prampt.common.BusinessException;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * A-공통4 채번 서비스 (AS-17). 프로젝트번호 = P + 착수연도 4자리 + 연도별 순번 3자리 (예: P2026010).
 * 직원번호는 {@link EmployeeIdService}.
 *
 * 반드시 프로젝트 INSERT와 같은 트랜잭션 안에서 호출 (MANDATORY): 등록이 실패해 롤백되면 번호도 되돌아가
 * 번호가 비지 않고, 커밋 전까지 행 잠금이 유지돼 동시 등록이 줄을 섭니다.
 */
@Profile("oracle")
@Service
public class ProjectIdService {
    static final String COUNTER_TYPE = "프로젝트";
    static final int MAX_NO = 999;

    private final IdCounterMapper mapper;

    public ProjectIdService(IdCounterMapper mapper) { this.mapper = mapper; }

    @Transactional(propagation = Propagation.MANDATORY)
    public String next(int startYear) {
        int no = IdCounters.nextNo(mapper, COUNTER_TYPE, startYear, MAX_NO, () -> new BusinessException("AS-17",
            HttpStatus.CONFLICT, startYear + "년에 부여할 수 있는 프로젝트번호(999번)를 모두 사용했습니다."));
        return "P%d%03d".formatted(startYear, no);
    }
}
