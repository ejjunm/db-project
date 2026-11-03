package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import java.time.LocalDate;
import org.junit.jupiter.api.Test;

/** 서로 호출하는 메서드 #1(B), #9(C) 단위 테스트. */
class EmployeeServiceTest {
    private final FakeEmployeeMapper mapper = new FakeEmployeeMapper();
    private final EmployeeService service = new EmployeeService(mapper);

    EmployeeServiceTest() {
        mapper.add("20260005", "dev@prampt.co.kr", "x", "개발", "일반직원", "재직", LocalDate.of(2026, 1, 5));
        mapper.add("20260002", "old@prampt.co.kr", "x", "개발", "일반직원", "퇴직", LocalDate.of(2026, 1, 5));
        mapper.add("20260020", "mkt@prampt.co.kr", "x", "마케팅", "일반직원", "재직", LocalDate.of(2026, 1, 5));
    }

    @Test void findForAssignment() {
        var dev = service.findForAssignment("20260005").orElseThrow();
        assertTrue(dev.assignable());
        assertEquals(LocalDate.of(2026, 1, 5), dev.hireDate());
        assertFalse(service.findForAssignment("20260002").orElseThrow().assignable(), "퇴직");
        assertFalse(service.findForAssignment("20260020").orElseThrow().assignable(), "개발 직군 아님");
        assertTrue(service.findForAssignment("99999999").isEmpty());
    }

    @Test void isActive() {
        assertTrue(service.isActive("20260005"));
        assertFalse(service.isActive("20260002"), "퇴직");
        assertFalse(service.isActive("99999999"), "없는 직원");
    }
}
