package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.employee.dto.LoginAccount;
import com.prampt.stub.EmployeeRules.AssignableEmployee;
import java.time.LocalDate;
import java.util.Map;
import org.junit.jupiter.api.Test;

/** 서로 호출하는 메서드 #1(B), #9(C) 단위 테스트. */
class EmployeeServiceTest {
    private static final AssignableEmployee DEV = new AssignableEmployee("20260005", LocalDate.of(2026, 1, 5), true);
    private static final Map<String, String> STATUS = Map.of("20260005", "재직", "20260002", "퇴직");

    private final EmployeeService service = new EmployeeService(new EmployeeMapper() {
        @Override public boolean existsLoginId(String loginId) { return false; }
        @Override public int insert(String a, String b, String c, String d, String e, String f, String g,
                                    LocalDate h, String i) { return 0; }
        @Override public LoginAccount findLoginAccount(String loginId) { return null; }
        @Override public AssignableEmployee findAssignable(String id) { return DEV.employeeId().equals(id) ? DEV : null; }
        @Override public String findEmploymentStatus(String id) { return STATUS.get(id); }
    });

    @Test void findForAssignment() {
        assertEquals(DEV, service.findForAssignment("20260005").orElseThrow());
        assertTrue(service.findForAssignment("99999999").isEmpty());
    }

    @Test void isActive() {
        assertTrue(service.isActive("20260005"));
        assertFalse(service.isActive("20260002"), "퇴직");
        assertFalse(service.isActive("99999999"), "없는 직원");
    }
}
