package com.prampt.auth;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.auth.dto.SignupRequest;
import com.prampt.auth.dto.SignupVerifyRequest;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.security.InviteCode;
import com.prampt.employee.FakeEmployeeMapper;
import java.sql.SQLException;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-01~A-03 서비스 로직 단위 테스트. DB 대신 메모리 가짜 매퍼를 씁니다. */
class AuthServiceTest {
    private static final String CODE = "PRMT-7K2Q";
    private static final LocalDate TODAY = LocalDate.of(2026, 12, 1);
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);   // 테스트 속도용 낮은 cost
    private final FakeEmployeeMapper mapper = new FakeEmployeeMapper();
    private final AuthService service = new AuthService(mapper, encoder,
        Clock.fixed(TODAY.atStartOfDay(ZoneId.of("Asia/Seoul")).toInstant(), ZoneId.of("Asia/Seoul")));

    AuthServiceTest() {
        // 인사가 등록만 하고 아직 가입하지 않은 신입 (A-19). 초대 코드는 해시만 저장
        FakeEmployeeMapper.Emp hire = mapper.add("20260010", null, null, "개발", "일반직원", "재직", LocalDate.of(2026, 11, 2));
        hire.name = "정성우";
        hire.inviteCodeHash = InviteCode.hash(CODE);
        hire.inviteExpiresAt = TODAY.plusDays(3);
    }

    private static SignupRequest signup(String email, String employeeId, String name, String code) {
        return new SignupRequest(employeeId, name, code, email, "Abcd123!");
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void verifyReturnsRegisteredInfo() {
        // 대소문자·하이픈은 무시 (전화로 불러 줘도 입력 가능)
        var info = service.verify(new SignupVerifyRequest(" 20260010 ", " 정성우 ", "prmt7k2q"));
        assertEquals("정성우", info.employeeName());
        assertEquals(LocalDate.of(2026, 11, 2), info.hireDate());
        assertEquals("개발", info.jobGroup());
    }

    @Test void unknownIdAndMismatchLookTheSame() {
        // 직원번호가 있는지 떠볼 수 없도록 같은 코드·상태
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20269999", "정성우", CODE)));
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20260010", "정성후", CODE)));
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20260010", "정성우", "PRMT-7K2R")));
    }

    @Test void expiredInviteIsRejected() {
        mapper.employees.get("20260010").inviteExpiresAt = TODAY.minusDays(1);
        expect("SFR-001-05", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20260010", "정성우", CODE)));
        // 만료일 당일까지는 가입 가능
        mapper.employees.get("20260010").inviteExpiresAt = TODAY;
        assertEquals("20260010", service.signup(signup("jung@prampt.co.kr", "20260010", "정성우", CODE)));
    }

    @Test void employeeWithoutInviteCannotSignUp() {
        mapper.employees.get("20260010").inviteCodeHash = null;
        mapper.employees.get("20260010").inviteExpiresAt = null;
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20260010", "정성우", CODE)));
    }

    @Test void signupLinksAccountToRegisteredEmployee() {
        assertEquals("20260010", service.signup(signup(" Jung@Prampt.co.kr ", "20260010", "정성우", CODE)));
        FakeEmployeeMapper.Emp row = mapper.employees.get("20260010");
        assertEquals("jung@prampt.co.kr", row.loginId);
        assertNull(row.inviteCodeHash, "초대 코드는 한 번 쓰면 폐기");
        assertTrue(encoder.matches("Abcd123!", row.password), "비밀번호는 bcrypt로 저장");
        assertEquals("일반직원", row.authLevel);
        assertEquals(new SessionUser("20260010", "정성우", "일반직원"), service.login("jung@prampt.co.kr", "Abcd123!"));
    }

    @Test void inviteCannotBeReusedAfterSignup() {
        service.signup(signup("jung@prampt.co.kr", "20260010", "정성우", CODE));
        // 코드가 폐기돼 불일치와 같은 400 (이미 가입했는지 떠볼 수 없음)
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("20260010", "정성우", CODE)));
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.signup(signup("other@prampt.co.kr", "20260010", "정성우", CODE)));
    }

    @Test void signupWithoutMatchingIdentityIsRejected() {
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.signup(signup("jung@prampt.co.kr", "20260010", "김철수", CODE)));
        assertNull(mapper.employees.get("20260010").loginId);
    }

    @Test void signupDuplicateEmailIs409() {
        mapper.add("20240001", "jung@prampt.co.kr", "x", "개발", "일반직원", "재직", LocalDate.of(2024, 1, 15));
        expect("DAR-001", HttpStatus.CONFLICT, () -> service.signup(signup("JUNG@prampt.co.kr", "20260010", "정성우", CODE)));
    }

    @Test void retiredCannotSignUp() {
        mapper.employees.get("20260010").status = "퇴직";
        expect("SER-001", HttpStatus.FORBIDDEN, () -> service.verify(new SignupVerifyRequest("20260010", "정성우", CODE)));
    }

    @Test void signupInvalidInputIs400BeforeTouchingDb() {
        expect("SER-002", HttpStatus.BAD_REQUEST,
            () -> service.signup(new SignupRequest("20260010", "정성우", CODE, "jung@prampt.co.kr", "weak")));
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.verify(new SignupVerifyRequest("2026010", "정성우", CODE)));
        assertNull(mapper.employees.get("20260010").loginId);
    }

    @Test void signupDuplicateConstraintsAreTranslated() {
        expect("DAR-002", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("UQ_EMPLOYEE_RRNHASH")); });
        expect("DAR-001", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("UQ_EMPLOYEE_LOGINID")); });
        expect("DB_DUPLICATE", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("OTHER")); });
    }

    @Test void loginIdCheck() {
        service.signup(signup("jung@prampt.co.kr", "20260010", "정성우", CODE));
        assertFalse(service.isLoginIdAvailable("Jung@Prampt.co.kr"));
        assertTrue(service.isLoginIdAvailable("lee@prampt.co.kr"));
        expect("DAR-001", HttpStatus.BAD_REQUEST, () -> service.isLoginIdAvailable("kim"));
    }

    @Test void loginSuccess() {
        mapper.add("20240001", "kimminjun@prampt.co.kr", encoder.encode("Manager123!"), "개발", "경영진", "재직",
            LocalDate.of(2024, 1, 15)).name = "김민준";
        SessionUser user = service.login(" KimMinjun@Prampt.co.kr", "Manager123!");
        assertEquals("kimminjun@prampt.co.kr", mapper.lastLoginLookup, "소문자로 바꿔 조회");
        assertEquals(new SessionUser("20240001", "김민준", "경영진"), user);
        assertTrue(user.isManager());
    }

    @Test void loginFailures() {
        mapper.add("20260002", "kang@prampt.co.kr", encoder.encode("Employee123!"), "개발", "일반직원", "재직",
            LocalDate.of(2026, 1, 5));
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("kang@prampt.co.kr", "Wrong123!"));
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("not-an-email", "Employee123!"));
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("nobody@prampt.co.kr", "Employee123!"));
    }

    @Test void retiredCannotLogin() {
        mapper.add("20260002", "kang@prampt.co.kr", encoder.encode("Employee123!"), "개발", "일반직원", "퇴직",
            LocalDate.of(2026, 1, 5));
        expect("SER-001", HttpStatus.FORBIDDEN, () -> service.login("kang@prampt.co.kr", "Employee123!"));
        // 비밀번호가 틀리면 퇴직 여부를 알려 주지 않음
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("kang@prampt.co.kr", "Wrong123!"));
    }

    private static DuplicateKeyException dup(String constraint) {
        return new DuplicateKeyException("insert failed",
            new SQLException("ORA-00001: unique constraint (PRAMPT." + constraint + ") violated", "23000", 1));
    }
}
