package com.prampt.auth;

import static org.junit.jupiter.api.Assertions.*;

import com.prampt.auth.dto.SignupRequest;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.security.CryptoProperties;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.EmployeeMapper;
import com.prampt.employee.dto.LoginAccount;
import com.prampt.stub.EmployeeRules.AssignableEmployee;
import java.sql.SQLException;
import java.time.LocalDate;
import java.util.HashMap;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;

/** A-01~A-03 서비스 로직 단위 테스트. DB 대신 메모리 가짜 매퍼를 씁니다. */
class AuthServiceTest {
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder(4);   // 테스트 속도용 낮은 cost
    private final RrnCipher cipher = new RrnCipher(new CryptoProperties(
        "Q+DEiIsdg68IkeED5FSKv8GbS0JBd2FphYnavLoJNJI=", "TBq9n+cKm2ulnJH9jzIOkQXMEld8I//VoNYmuZbXJJ8="));
    private final FakeEmployeeMapper mapper = new FakeEmployeeMapper();
    private final AuthService service = new AuthService(mapper, encoder, cipher);

    private static SignupRequest signup(String email, String employeeId, String rrn) {
        return new SignupRequest(email, "Abcd123!", employeeId, "김철수", rrn, "학사", LocalDate.of(2026, 3, 2), "개발");
    }

    private static void expect(String code, HttpStatus status, Runnable r) {
        BusinessException e = assertThrows(BusinessException.class, r::run);
        assertEquals(code, e.code());
        assertEquals(status, e.status());
    }

    @Test void signupStoresHashedAndEncryptedValues() {
        assertEquals("20260031", service.signup(signup(" Kim@Prampt.co.kr ", "20260031", "900101-1234567")));
        Map<String, Object> row = mapper.rows.get("kim@prampt.co.kr");
        assertEquals("20260031", row.get("employeeId"));
        assertTrue(encoder.matches("Abcd123!", (String) row.get("password")), "비밀번호는 bcrypt로 저장");
        assertEquals("9001011234567", cipher.decrypt((String) row.get("rrnEncrypted")));
        assertEquals(cipher.hash("9001011234567"), row.get("rrnHash"));
    }

    @Test void signupDuplicateEmailIs409() {
        service.signup(signup("kim@prampt.co.kr", "20260031", "900101-1234567"));
        expect("DAR-001", HttpStatus.CONFLICT, () -> service.signup(signup("KIM@prampt.co.kr", "20260032", "900101-1234568")));
    }

    @Test void signupDuplicateConstraintsAreTranslated() {
        expect("DAR-002", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("UQ_EMPLOYEE_RRNHASH")); });
        expect("SFR-001-03", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("PK_EMPLOYEE")); });
        expect("DAR-001", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("UQ_EMPLOYEE_LOGINID")); });
        expect("DB_DUPLICATE", HttpStatus.CONFLICT, () -> { throw AuthService.translateDuplicate(dup("OTHER")); });
    }

    @Test void signupInvalidInputIs400BeforeTouchingDb() {
        expect("SFR-001-03", HttpStatus.BAD_REQUEST, () -> service.signup(signup("k@a.com", "20250001", "9001011234567")));
        assertTrue(mapper.rows.isEmpty());
    }

    @Test void loginIdCheck() {
        service.signup(signup("kim@prampt.co.kr", "20260031", "900101-1234567"));
        assertFalse(service.isLoginIdAvailable("Kim@Prampt.co.kr"));
        assertTrue(service.isLoginIdAvailable("lee@prampt.co.kr"));
        expect("DAR-001", HttpStatus.BAD_REQUEST, () -> service.isLoginIdAvailable("kim"));
    }

    @Test void loginSuccess() {
        mapper.account = new LoginAccount("20240001", "김민준", encoder.encode("Manager123!"), "경영진", "재직");
        SessionUser user = service.login(" KimMinjun@Prampt.co.kr", "Manager123!");
        assertEquals("kimminjun@prampt.co.kr", mapper.lastLookup, "소문자로 바꿔 조회");
        assertEquals(new SessionUser("20240001", "김민준", "경영진"), user);
        assertTrue(user.isManager());
    }

    @Test void loginFailures() {
        mapper.account = new LoginAccount("20260002", "강현우", encoder.encode("Employee123!"), "일반직원", "재직");
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("kang@prampt.co.kr", "Wrong123!"));
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("not-an-email", "Employee123!"));
        mapper.account = null;
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("nobody@prampt.co.kr", "Employee123!"));
    }

    @Test void retiredCannotLogin() {
        mapper.account = new LoginAccount("20260002", "강현우", encoder.encode("Employee123!"), "일반직원", "퇴직");
        expect("SER-001", HttpStatus.FORBIDDEN, () -> service.login("kang@prampt.co.kr", "Employee123!"));
        // 비밀번호가 틀리면 퇴직 여부를 알려 주지 않음
        expect("SER-002", HttpStatus.UNAUTHORIZED, () -> service.login("kang@prampt.co.kr", "Wrong123!"));
    }

    private static DuplicateKeyException dup(String constraint) {
        return new DuplicateKeyException("insert failed",
            new SQLException("ORA-00001: unique constraint (PRAMPT." + constraint + ") violated", "23000", 1));
    }

    /** 메모리 가짜 매퍼 */
    static class FakeEmployeeMapper implements EmployeeMapper {
        final Map<String, Map<String, Object>> rows = new HashMap<>();
        LoginAccount account;
        String lastLookup;

        @Override public boolean existsLoginId(String loginId) { return rows.containsKey(loginId); }
        @Override public int insert(String employeeId, String loginId, String password, String employeeName,
                                    String rrnEncrypted, String rrnHash, String finalEducation,
                                    LocalDate hireDate, String jobGroup) {
            rows.put(loginId, Map.of("employeeId", employeeId, "password", password,
                "rrnEncrypted", rrnEncrypted, "rrnHash", rrnHash));
            return 1;
        }
        @Override public LoginAccount findLoginAccount(String loginId) { lastLookup = loginId; return account; }
        @Override public AssignableEmployee findAssignable(String employeeId) { return null; }
        @Override public String findEmploymentStatus(String employeeId) { return null; }
    }
}
