package com.prampt.common.id;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.common.BusinessException;
import java.util.HashMap;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;

/** A-공통4 채번 로직 단위 테스트 (잠금·트랜잭션 자체는 Oracle에서 확인). */
class ProjectIdServiceTest {
    private final FakeCounter counter = new FakeCounter();
    private final ProjectIdService service = new ProjectIdService(counter);

    @Test void continuesFromLastNo() {
        counter.rows.put(2026, 9);                      // 시드: 2026년 9번까지 사용
        assertEquals("P2026010", service.next(2026));
        assertEquals("P2026011", service.next(2026));
        assertEquals(11, counter.rows.get(2026).intValue());
    }

    @Test void firstProjectOfYearCreatesRow() {
        assertEquals("P2028001", service.next(2028));
        assertEquals(1, counter.rows.get(2028).intValue());
    }

    @Test void rowCreatedConcurrentlyIsReused() {
        counter.createOnInsertConflict = 5;             // 다른 트랜잭션이 먼저 행을 만든 상황
        assertEquals("P2028006", service.next(2028));
    }

    @Test void exhaustedYearIs409() {
        counter.rows.put(2026, 999);
        BusinessException e = assertThrows(BusinessException.class, () -> service.next(2026));
        assertEquals("AS-17", e.code());
        assertEquals(HttpStatus.CONFLICT, e.status());
        assertEquals(999, counter.rows.get(2026).intValue(), "실패하면 번호를 올리지 않음");
    }

    static class FakeCounter implements IdCounterMapper {
        final Map<Integer, Integer> rows = new HashMap<>();
        Integer createOnInsertConflict;

        @Override public Integer lockLastNo(String type, int year) {
            assertEquals("프로젝트", type, "CK_IdCounter_Type 값");
            return rows.get(year);
        }
        @Override public int insert(String type, int year) {
            if (createOnInsertConflict != null) {
                rows.put(year, createOnInsertConflict);
                throw new DuplicateKeyException("PK_IDCOUNTER");
            }
            rows.put(year, 0);
            return 1;
        }
        @Override public int increase(String type, int year) { rows.merge(year, 1, Integer::sum); return 1; }
    }
}
