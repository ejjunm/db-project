package com.prampt.employee;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.career.CareerService;
import com.prampt.career.FakeCareerMapper;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.id.EmployeeIdService;
import com.prampt.common.id.IdCounterMapper;
import com.prampt.common.security.CryptoProperties;
import com.prampt.common.security.InviteCode;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.*;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-13 ~ A-21 서비스 로직. B 메서드 #3·#4는 가짜로 대신합니다. */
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
    /** 직원번호 카운터 (연도 → 마지막 순번). 2026년은 5번까지 사용 */
    private final Map<Integer, Integer> counter = new HashMap<>(Map.of(2026, 5));
    private final IdCounterMapper counterMapper = new IdCounterMapper() {
        @Override public Integer lockLastNo(String type, int year) { assertEquals("직원", type); return counter.get(year); }
        @Override public int insert(String type, int year) { counter.put(year, 0); return 1; }
        @Override public int increase(String type, int year) { counter.merge(year, 1, Integer::sum); return 1; }
    };
    private final EmployeeAdminService service = new EmployeeAdminService(employees, careers,
        new CareerService(careers, employees), rules, new EmployeeIdService(counterMapper), cipher, encoder,
        Clock.fixed(Instant.parse("2026-11-05T00:00:00Z"), ZoneId.of("Asia/Seoul")));
    private static final SessionUser MANAGER = new SessionUser("20240001", "대표", "경영진");
    private static final SessionUser HR = new SessionUser("20200007", "인사", "인사관리");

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
        employees.add("20200007", "hr@prampt.co.kr", "x", "경영관리", "인사관리", "재직", LocalDate.of(2020, 3, 2));
        employees.add("20210003", "admin@prampt.co.kr", "x", "경영관리", "일반직원", "재직", LocalDate.of(2021, 6, 1));
        employees.add("20160004", "hr2@prampt.co.kr", "x", "경영관리", "인사관리", "재직", LocalDate.of(2016, 3, 2));
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void searchMasksRrnAndRetiredHasNoCareer() {
        employees.employees.get("20200007").rrnEncrypted = cipher.encrypt("9101012000001");
        employees.employees.get("20210003").rrnEncrypted = cipher.encrypt("9001011000003");
        employees.employees.get("20160004").rrnEncrypted = cipher.encrypt("8501012000001");
        var all = service.search(new EmployeeSearchCondition(null, null, null, null, null, null, null));
        assertEquals(6, all.size());
        assertTrue(all.stream().allMatch(s -> s.rrn().endsWith("******")));
        assertNull(all.stream().filter(s -> s.employeeId().equals("20260002")).findFirst().orElseThrow().totalCareerMonths());
        assertEquals(1, service.search(new EmployeeSearchCondition(null, null, 1L, null, "재직", null, null)).size(), "기술 조건");
        assertEquals(2, service.search(new EmployeeSearchCondition(null, null, null, null, null, "인사관리", null)).size(), "권한 조건");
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
        expect("DAR-008", HttpStatus.CONFLICT, () -> service.updateHr(HR, "20260005", new HrUpdateRequest(null, null, null, "마케팅")));
        openAssignment.clear();
        service.updateHr(HR, "20260005", new HrUpdateRequest("고급", null, null, "마케팅"));
        assertEquals("마케팅", employees.employees.get("20260005").jobGroup);
        assertEquals("고급", employees.employees.get("20260005").techGrade);
    }

    @Test void hrHireDateChecksCareerAndAssignment() {
        expect("DAR-003", HttpStatus.CONFLICT,
            () -> service.updateHr(HR, "20260005", new HrUpdateRequest(null, null, LocalDate.of(2025, 6, 1), null)));
        expect("DAR-005", HttpStatus.CONFLICT,
            () -> service.updateHr(HR, "20260005", new HrUpdateRequest(null, null, LocalDate.of(2026, 4, 1), null)));
        service.updateHr(HR, "20260005", new HrUpdateRequest(null, null, LocalDate.of(2026, 2, 1), null));
        assertEquals(LocalDate.of(2026, 2, 1), employees.employees.get("20260005").hireDate);
        assertEquals("20260005", employees.employees.get("20260005").employeeId, "직원번호는 그대로");
    }

    @Test void hrRrnReencryptedAndDuplicateIs409() {
        service.updateHr(HR, "20260005", new HrUpdateRequest(null, "900101-1234568", null, null));
        assertEquals("9001011234568", cipher.decrypt(employees.employees.get("20260005").rrnEncrypted));
        employees.employees.get("20240001").rrnHash = cipher.hash("8001011000001");
        expect("DAR-002", HttpStatus.CONFLICT,
            () -> service.updateHr(HR, "20260005", new HrUpdateRequest(null, "800101-1000001", null, null)));
    }

    @Test void authLevel() {
        service.updateAuthLevel(MANAGER, "20260005", new AuthLevelRequest("경영진"));
        assertEquals("경영진", employees.employees.get("20260005").authLevel);
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateAuthLevel(MANAGER, "20240001", new AuthLevelRequest("일반직원")));
        expect("NOT_FOUND", HttpStatus.NOT_FOUND, () -> service.updateAuthLevel(MANAGER, "99999999", new AuthLevelRequest("경영진")));
    }

    @Test void hrRoleOnlyForManagementJobGroup() {
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateAuthLevel(MANAGER, "20260005", new AuthLevelRequest("인사관리")));
        service.updateAuthLevel(MANAGER, "20210003", new AuthLevelRequest("인사관리"));
        assertEquals("인사관리", employees.employees.get("20210003").authLevel);
        // 인사 담당자를 다른 직군으로 옮기려면 권한부터 내려야 함 (CK_Employee_HrRole)
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateHr(HR, "20210003", new HrUpdateRequest(null, null, null, "마케팅")));
    }

    @Test void onlyExecutivesGrantOrRevokeRoles() {
        // 인사가 인사 담당자를 늘리거나 동료를 강등하거나 임원 권한을 얻는 일을 모두 막음
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateAuthLevel(HR, "20210003", new AuthLevelRequest("인사관리")));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateAuthLevel(HR, "20160004", new AuthLevelRequest("일반직원")));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateAuthLevel(HR, "20260005", new AuthLevelRequest("경영진")));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateAuthLevel(HR, "20240001", new AuthLevelRequest("일반직원")));
        assertEquals("일반직원", employees.employees.get("20210003").authLevel);
        assertEquals("인사관리", employees.employees.get("20160004").authLevel);
    }

    @Test void hrCannotTouchPrivilegedAccounts() {
        // 임원·동료 인사 담당자의 비밀번호를 초기화해 그 계정으로 로그인하는 일을 막음
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.resetPassword(HR, "20240001"));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.resetPassword(HR, "20160004"));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateStatus(HR, "20240001", new EmploymentStatusRequest("퇴직")));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.updateStatus(HR, "20160004", new EmploymentStatusRequest("퇴직")));
        // 경영진은 처리 가능, 일반 직원 대상은 인사가 처리
        service.resetPassword(MANAGER, "20160004");
        service.resetPassword(HR, "20260005");
        service.updateStatus(HR, "20260005", new EmploymentStatusRequest("퇴직"));
        assertEquals("퇴직", employees.employees.get("20260005").status);
    }

    @Test void nobodyEditsOwnHrRecord() {
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateHr(HR, "20200007", new HrUpdateRequest("특급", null, null, null)));
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateHr(MANAGER, "20240001", new HrUpdateRequest("특급", null, null, null)));
        // 다른 인사 담당자의 인사정보는 수정 가능 (인사 기록 관리는 인사 업무)
        service.updateHr(HR, "20160004", new HrUpdateRequest(null, null, LocalDate.of(2016, 3, 3), null));
        assertEquals(LocalDate.of(2016, 3, 3), employees.employees.get("20160004").hireDate);
    }

    @Test void resetPassword() {
        String temp = service.resetPassword(MANAGER, "20260005").tempPassword();
        assertTrue(PasswordPolicy.isValid(temp));
        assertTrue(encoder.matches(temp, employees.employees.get("20260005").password));
    }

    @Test void retireAndRestore() {
        openAssignment.add("20260005");
        expect("DAR-008", HttpStatus.CONFLICT, () -> service.updateStatus(MANAGER, "20260005", new EmploymentStatusRequest("퇴직")));
        expect("SER-005", HttpStatus.CONFLICT, () -> service.updateStatus(MANAGER, "20240001", new EmploymentStatusRequest("퇴직")));
        openAssignment.clear();
        service.updateStatus(MANAGER, "20260005", new EmploymentStatusRequest("퇴직"));
        assertEquals("퇴직", employees.employees.get("20260005").status);
        service.updateStatus(MANAGER, "20260005", new EmploymentStatusRequest("재직"));
        assertEquals("재직", employees.employees.get("20260005").status);
    }

    private static RegisterEmployeeRequest newHire(String rrn, LocalDate hireDate) {
        return new RegisterEmployeeRequest("신입사원", rrn, "학사", hireDate, "개발", null);
    }

    @Test void registerIssuesNextIdOfHireYearWithoutAccount() {
        RegisteredEmployee first = service.register(newHire("020101-3000001", LocalDate.of(2026, 12, 14)));
        assertEquals("20260006", first.employeeId(), "2026년 5번 다음");
        assertEquals("20270001", service.register(newHire("020101-3000002", LocalDate.of(2027, 1, 4))).employeeId(),
            "입사연도 기준, 그 해 첫 번호");
        FakeEmployeeMapper.Emp row = employees.employees.get("20260006");
        assertNull(row.loginId, "계정은 직원이 가입할 때 생김");
        assertTrue(first.inviteCode().matches("[A-Z2-9]{4}-[A-Z2-9]{4}"), first.inviteCode());
        assertEquals(InviteCode.hash(first.inviteCode()), row.inviteCodeHash, "원문이 아니라 해시만 저장");
        assertEquals(LocalDate.of(2026, 11, 19), first.inviteExpiresAt(), "발급일부터 14일");
        assertEquals("일반직원", row.authLevel);
        assertEquals("0201013000001", cipher.decrypt(row.rrnEncrypted));
        assertEquals(2, service.search(new EmployeeSearchCondition(null, null, null, null, null, null, false)).size(),
            "미가입 직원 조건");
    }

    @Test void registerRejectsDuplicatePersonAndFarFutureHire() {
        expect("DAR-002", HttpStatus.CONFLICT, () -> service.register(newHire("900101-1234567", LocalDate.of(2026, 12, 1))));
        expect("AS-16", HttpStatus.BAD_REQUEST, () -> service.register(newHire("020101-3000003", LocalDate.of(2027, 12, 1))));
    }

    @Test void cancelOnlyBeforeSignup() {
        String id = service.register(newHire("020101-3000004", LocalDate.of(2026, 12, 14))).employeeId();
        expect("SER-002", HttpStatus.CONFLICT, () -> service.resetPassword(HR, id));
        service.cancelRegistration(HR, id);
        assertFalse(employees.employees.containsKey(id));
        expect("DAR-018", HttpStatus.CONFLICT, () -> service.cancelRegistration(HR, "20260005"));
    }

    @Test void reissueInviteReplacesOldCode() {
        RegisteredEmployee hire = service.register(newHire("020101-3000005", LocalDate.of(2026, 12, 14)));
        InviteResponse again = service.reissueInvite(HR, hire.employeeId());
        assertNotEquals(hire.inviteCode(), again.inviteCode());
        FakeEmployeeMapper.Emp row = employees.employees.get(hire.employeeId());
        assertEquals(InviteCode.hash(again.inviteCode()), row.inviteCodeHash, "이전 코드는 못 씀");
        expect("SER-002", HttpStatus.CONFLICT, () -> service.reissueInvite(HR, "20260005"));
        row.authLevel = "경영진";
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.reissueInvite(HR, hire.employeeId()));
        expect("SER-005", HttpStatus.FORBIDDEN, () -> service.cancelRegistration(HR, hire.employeeId()));
        service.reissueInvite(MANAGER, hire.employeeId());
    }
}
