package com.prampt.common.id;

import com.prampt.common.BusinessException;
import org.springframework.context.annotation.Profile;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * 직원번호 채번 (AS-16). 직원번호 = 입사연도 4자리 + 연도별 순번 4자리 (예: 20260011).
 * 인사가 직원을 등록할 때 발급하며, 연도는 등록일이 아니라 입사일 기준입니다.
 *
 * 반드시 직원 INSERT와 같은 트랜잭션 안에서 호출 (MANDATORY).
 * 그 연도 카운터가 처음 만들어질 때는 이미 있는 사번의 최대 순번부터 이어서 셉니다 (IdCounterMapper.insert).
 */
@Profile("oracle")
@Service
public class EmployeeIdService {
    static final String COUNTER_TYPE = "직원";
    static final int MAX_NO = 9999;

    private final IdCounterMapper mapper;

    public EmployeeIdService(IdCounterMapper mapper) { this.mapper = mapper; }

    @Transactional(propagation = Propagation.MANDATORY)
    public String next(int hireYear) {
        int no = IdCounters.nextNo(mapper, COUNTER_TYPE, hireYear, MAX_NO, () -> new BusinessException("AS-16",
            HttpStatus.CONFLICT, hireYear + "년 입사자에게 부여할 수 있는 직원번호(9999번)를 모두 사용했습니다."));
        return "%d%04d".formatted(hireYear, no);
    }
}
