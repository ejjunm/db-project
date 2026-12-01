package com.prampt.common.id;

import com.prampt.common.BusinessException;
import java.util.function.Supplier;
import org.springframework.dao.DuplicateKeyException;

/**
 * 프로젝트번호·직원번호 공통 채번 (AS-16, AS-17). 연도 행을 FOR UPDATE로 잠그고 순번을 1 올립니다.
 * 호출하는 쪽이 번호를 쓰는 INSERT와 같은 트랜잭션 안에서 불러야 합니다: 실패해 롤백되면 번호도 되돌아가
 * 번호가 비지 않고, 커밋 전까지 행 잠금이 유지돼 동시 등록이 줄을 섭니다.
 */
final class IdCounters {
    private IdCounters() {}

    static int nextNo(IdCounterMapper mapper, String type, int year, int maxNo, Supplier<BusinessException> exhausted) {
        Integer lastNo = mapper.lockLastNo(type, year);
        if (lastNo == null) {
            // 그 연도 첫 등록: 행을 만들고 다시 잠금.
            // 두 요청이 동시에 만들면 한쪽은 PK 충돌 → 이미 생긴 행을 잠그면 되므로 무시.
            try {
                mapper.insert(type, year);
            } catch (DuplicateKeyException alreadyCreated) {
                // 다른 트랜잭션이 먼저 만든 경우
            }
            lastNo = mapper.lockLastNo(type, year);
        }
        if (lastNo >= maxNo) throw exhausted.get();
        mapper.increase(type, year);
        return lastNo + 1;
    }
}
