package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.career.CareerService;
import com.prampt.career.FakeCareerMapper;
import com.prampt.common.BusinessException;
import com.prampt.common.security.CryptoProperties;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.*;
import java.util.HashSet;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-13 ~ A-18 서비스 로직. B 메서드 #3·#4는 가짜로 대신합니다. */
class EmployeeAdminServiceTest {
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);
    private final RrnCipher cipher = new RrnCipher(new CryptoProperties(
        "Q+DEiIsdg68IkeED5FSKv8GbS0JBd2FphYnavLoJNJI=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8="));
    private final FakeEmployeeMapper employees = new FakeEmployeeMapper();
    private final FakeCareerMapper careers = new FakeCareerMapper();
    private final Set<String> openAssignment = new HashSet<>();
    private LocalDate earliestAssignment = LocalDate.of(2026, 3, 1);

    private final AssignmentRuleService rules = new AssignmentRuleService(null, Clock.systemDefaultZone()) {
        @Override public boolean hasOpenAssignment(String id) { return openAssignment.contains(id); }
        @Override public boolean hasAssignmentBefore(String id, LocalDate date) { return earliestAssignment.isBefore(date); }
    };
    private final EmployeeAdminService service = new EmployeeAdminService(employees, careers,
        new CareerService(careers, employees), rules, cipher, encoder,
        Clock.fixed(Instant.parse("2026-11-05T00:00:00Z"), ZoneId.of("Asia/Seoul")));

    EmployeeAdminServiceTest() {
        employees.add("20240001", "boss@prampt.co.kr", "x", "개발", "경영진", "재직", LocalDate.of(2024, 1, 15))
            .rrnEncrypted = cipher.encrypt("8001011000001");
        FakeEmployeeMapper.Emp dev = employees.add("20260005", "dev@prampt.co.kr", "x", "개발", "일반직원", "재직",
            LocalDate.of(2026, 1, 5));
        dev.rrnEncrypted = cipher.encrypt("9001011234567");
        dev.rrnHash = cipher.hash("9001011234567");
        dev.skills.add(1L);
        employees.add("20260002", "old@prampt.co.kr", "x", "개발", "일반직원", "퇴직", LocalDate.of(2026, 1, 5))
            .rrnEncrypted = cipher.encrypt("9501011000002");
        careers.add("20260005", "2020-01-01", "2025-06-30");
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void searchMasksRrnAndRetiredHasNoCareer() {
        var all = service.search(new EmployeeSearchCondition(null, null, null, null, null));
        assertEquals(3, all.size());
        assertTrue(all.stream().allMatch(s -> s.rrn().endsWith("******")));
        assertNull(all.stream().filter(s -> s.employeeId().equals("20260002")).findFirst().orElseThrow().totalCareerMonths());
        assertEquals(1, service.search(new EmployeeSearchCondition(null, null, 1L, null, "재직")).size(), "기술 조건");
    }

    @Test void detailIncludesCareersAndSkills() {
        EmployeeDetail d = service.detail("20260005");
        assertEquals(1, d.careers().size());
        assertEquals(1, d.skills().size());
        assertEquals("900101-1******", d.rrn());
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.detail("99999999"));
    }

    @Test void hrJobGroupChangeBlockedByOpenAssignment() {
        openAssignment.add("20260005");
        expect("DAR-008", HttpStatus.CONFLICT, () -> service.updateHr("20260005", new HrUpdateRequest(null, null, null, "마케팅")));
        openAssignment.clear();
        service.updateHr("20260005", new HrUpdateRequest("고급", null, null, "마케팅"));
        assertEquals("마케팅", employees.employees.get("20260005").jobGroup);
        assertEquals("고급", employees.employees.get("20260005").techGrade);
    }

    @Test void hrHireDateChecksCareerAndAssignment() {
        expect("DAR-003", HttpStatus.CONFLICT,
            () -> service.updateHr("20260005", new HrUpdateRequest(null, null, LocalDate.of(2025, 6, 1), null)));
        expect("DAR-005", HttpStatus.CONFLICT,
            () -> service.updateHr("20260005", new HrUpdateRequest(null, null, LocalDate.of(2026, 4, 1), null)));
        service.updateHr("20260005", new HrUpdateRequest(null, null, LocalDate.of(2026, 2, 1), null));
        assertEquals(LocalDate.of(2026, 2, 1), employees.employees.get("20260005").hireDate);
        assertEquals("20260005", employees.employees.get("20260005").employeeId, "직원번호는 그대로");
    }

    @Test void hrRrnReencryptedAndDuplicateIs409() {
        service.updateHr("20260005", new HrUpdateRequest(null, "900101-1234568", null, null));
        assertEquals("9001011234568", cipher.decrypt(employees.employees.get("20260005").rrnEncrypted));
        employees.employees.get("20240001").rrnHash = cipher.hash("8001011000001");
        expect("DAR-002", HttpStatus.CONFLICT,
            () -> service.updateHr("20260005", new HrUpdateRequest(null, "800101-1000001", null, null)));
    }

    @Test void authLevel() {
        service.updateAuthLevel("20240001", "20260005", new AuthLevelRequest("경영진"));
        assertEquals("경영진", employees.employees.get("20260005").authLevel);
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateAuthLevel("20240001", "20240001", new AuthLevelRequest("일반직원")));
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.updateAuthLevel("20240001", "99999999", new AuthLevelRequest("경영진")));
    }

    @Test void resetPassword() {
        String temp = service.resetPassword("20260005").tempPassword();
        assertTrue(PasswordPolicy.isValid(temp));
        assertTrue(encoder.matches(temp, employees.employees.get("20260005").password));
    }

    @Test void retireAndRestore() {
        openAssignment.add("20260005");
        expect("DAR-008", HttpStatus.CONFLICT, () -> service.updateStatus("20240001", "20260005", new EmploymentStatusRequest("퇴직")));
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateStatus("20240001", "20240001", new EmploymentStatusRequest("퇴직")));
        openAssignment.clear();
        service.updateStatus("20240001", "20260005", new EmploymentStatusRequest("퇴직"));
        assertEquals("퇴직", employees.employees.get("20260005").status);
        service.updateStatus("20240001", "20260005", new EmploymentStatusRequest("재직"));
        assertEquals("재직", employees.employees.get("20260005").status);
    }
}
