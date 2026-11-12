package com.prampt.career;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.career.dto.CareerRequest;
import com.prampt.common.BusinessException;
import com.prampt.employee.FakeEmployeeMapper;
import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

/** A-08·09·10·19 서비스 로직 */
class CareerServiceTest {
    private final FakeEmployeeMapper employees = new FakeEmployeeMapper();
    private final FakeCareerMapper careers = new FakeCareerMapper();
    private final CareerService service = new CareerService(careers, employees);
    private final long existing;
    private final long others;

    CareerServiceTest() {
        employees.add("20260005", "kim@prampt.co.kr", "x", "개발", "일반직원", "재직", LocalDate.of(2026, 1, 5));
        employees.add("20260006", "lee@prampt.co.kr", "x", "개발", "일반직원", "재직", LocalDate.of(2026, 1, 5));
        existing = careers.add("20260005", "2020-01-01", "2021-12-31");
        others = careers.add("20260006", "2019-01-01", "2019-12-31");
    }

    private static CareerRequest req(String start, String end) {
        return new CareerRequest("회사", LocalDate.parse(start), LocalDate.parse(end), "개발자", null);
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void listOnlyMine() {
        var list = service.list("20260005");
        assertEquals(1, list.careers().size());
        assertEquals("1년", list.priorCareer());
    }

    @Test void create() {
        long id = service.create("20260005", req("2022-01-01", "2025-12-31"));
        assertEquals("20260005", careers.findOwner(id));
        expect("DAR-003", HttpStatus.CONFLICT, () -> service.create("20260005", req("2021-06-01", "2021-12-31")));
        expect("DAR-003", HttpStatus.CONFLICT, () -> service.create("20260005", req("2025-12-01", "2026-01-05")));
        expect("DAR-003", HttpStatus.BAD_REQUEST, () -> service.create("20260005", req("2019-12-31", "2019-01-01")));
    }

    @Test void updateOwnCareerExcludingSelf() {
        service.update("20260005", existing, req("2019-06-01", "2022-06-30"));
        assertEquals(LocalDate.parse("2019-06-01"), careers.items.get(existing).startDate());
    }

    @Test void updateOthersCareerIs403AndMissingIs404() {
        expect("ACCESS_DENIED", HttpStatus.FORBIDDEN, () -> service.update("20260005", others, req("2019-01-01", "2019-06-30")));
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.update("20260005", 999L, req("2019-01-01", "2019-06-30")));
    }

    @Test void deleteOwnCareerOnly() {
        expect("ACCESS_DENIED", HttpStatus.FORBIDDEN, () -> service.delete("20260005", others));
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.delete("20260005", 999L));
        assertTrue(careers.items.containsKey(others));
        service.delete("20260005", existing);
        assertTrue(service.list("20260005").careers().isEmpty());
    }
}
