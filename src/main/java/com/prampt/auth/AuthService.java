package com.prampt.auth;

import com.prampt.auth.dto.SignupRequest;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.auth.SessionUserLookup;
import com.prampt.common.code.CodeValues;
import com.prampt.common.security.EmailPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.EmployeeIdPolicy;
import com.prampt.employee.EmployeeMapper;
import com.prampt.employee.dto.LoginAccount;
import java.util.Locale;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** A-01 회원가입, A-02 이메일 중복 확인, A-03 로그인, 로그인 세션 최신화 */
@Profile("oracle")
@Service
public class AuthService implements SessionUserLookup {
    /** 없는 이메일로 로그인할 때도 bcrypt 비교를 한 번 해서, 응답 시간으로 가입 여부가 드러나지 않게 함 */
    private static final String DUMMY_HASH = "$2a$10$fgtkAlV0dTnx55d.18vgwe80Y96jMjhGFH7cVAMIozqZqDr2V3DMq";

    private final EmployeeMapper employeeMapper;
    private final PasswordEncoder passwordEncoder;
    private final RrnCipher rrnCipher;

    public AuthService(EmployeeMapper employeeMapper, PasswordEncoder passwordEncoder, RrnCipher rrnCipher) {
        this.employeeMapper = employeeMapper;
        this.passwordEncoder = passwordEncoder;
        this.rrnCipher = rrnCipher;
    }

    /**
     * A-01. 형식 검사(DAR-001 이메일, SER-002 비밀번호, DAR-002 주민번호, SFR-001-03 직원번호) → 저장.
     * 중복은 제약조건으로 막고 어떤 값이 겹쳤는지 409로 알려 줍니다.
     */
    @Transactional
    public String signup(SignupRequest request) {
        SignupRequest req = request.checked();
        if (employeeMapper.existsLoginId(req.loginId())) {
            throw duplicateLoginId();
        }
        try {
            employeeMapper.insert(req.employeeId(), req.loginId(), passwordEncoder.encode(req.password()),
                req.employeeName(), rrnCipher.encrypt(req.rrn()), rrnCipher.hash(req.rrn()),
                req.finalEducation(), req.hireDate(), req.jobGroup());
        } catch (DuplicateKeyException e) {
            throw translateDuplicate(e);
        }
        return req.employeeId();
    }

    /** A-02. 형식이 틀리면 400 DAR-001. 최종 보장은 가입 시 UNIQUE 제약. */
    @Transactional(readOnly = true)
    public boolean isLoginIdAvailable(String loginId) {
        return !employeeMapper.existsLoginId(EmailPolicy.normalize(loginId));
    }

    /**
     * A-03. 성공하면 세션에 넣을 사용자를 돌려줍니다 (세션 저장은 컨트롤러에서).
     * 이메일·비밀번호가 틀리면 401 SER-002 (어느 쪽이 틀렸는지 알려 주지 않음), 퇴직자는 403 SER-001.
     */
    @Transactional(readOnly = true)
    public SessionUser login(String loginId, String password) {
        LoginAccount account = EmailPolicy.isValid(loginId)
            ? employeeMapper.findLoginAccount(EmailPolicy.normalize(loginId))
            : null;
        boolean matches = passwordEncoder.matches(password, account == null ? DUMMY_HASH : account.password());
        if (account == null || !matches) {
            throw new BusinessException("SER-002", HttpStatus.UNAUTHORIZED, "이메일 또는 비밀번호가 올바르지 않습니다.");
        }
        if (CodeValues.RETIRED.equals(account.employmentStatus())) {
            throw new BusinessException("SER-001", HttpStatus.FORBIDDEN, "퇴직 처리된 계정은 로그인할 수 없습니다.");
        }
        return new SessionUser(account.employeeId(), account.employeeName(), account.authLevel());
    }

    /** A-공통1. 로그인 뒤 권한 변경·퇴직을 요청마다 반영하기 위한 조회 (SessionRefreshInterceptor) */
    @Override
    @Transactional(readOnly = true)
    public Optional<SessionUser> findActive(String employeeId) {
        return Optional.ofNullable(employeeMapper.findActiveSessionUser(employeeId));
    }

    /** ORA-00001 메시지의 제약조건 이름으로 무엇이 겹쳤는지 구분 */
    static BusinessException translateDuplicate(DuplicateKeyException e) {
        Throwable cause = e.getMostSpecificCause();
        String message = (cause == null ? String.valueOf(e.getMessage()) : String.valueOf(cause.getMessage()))
            .toUpperCase(Locale.ROOT);
        if (message.contains("UQ_EMPLOYEE_LOGINID")) return duplicateLoginId();
        if (message.contains("UQ_EMPLOYEE_RRNHASH")) {
            return new BusinessException("DAR-002", HttpStatus.CONFLICT, "이미 가입된 주민등록번호입니다.");
        }
        if (message.contains("PK_EMPLOYEE")) {
            return new BusinessException(EmployeeIdPolicy.CODE, HttpStatus.CONFLICT, "이미 등록된 직원번호입니다.");
        }
        return new BusinessException("DB_DUPLICATE", HttpStatus.CONFLICT, "이미 등록된 데이터입니다.");
    }

    private static BusinessException duplicateLoginId() {
        return new BusinessException(EmailPolicy.CODE, HttpStatus.CONFLICT, "이미 사용 중인 이메일입니다.");
    }
}
