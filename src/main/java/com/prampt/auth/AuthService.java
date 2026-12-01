package com.prampt.auth;

import com.prampt.auth.dto.SignupRequest;
import com.prampt.auth.dto.SignupVerifyRequest;
import com.prampt.auth.dto.SignupVerifyResponse;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.auth.SessionUserLookup;
import com.prampt.common.code.CodeValues;
import com.prampt.common.security.EmailPolicy;
import com.prampt.common.security.InviteCode;
import com.prampt.employee.EmployeeMapper;
import com.prampt.employee.dto.LoginAccount;
import com.prampt.employee.dto.SignupTarget;
import java.time.Clock;
import java.time.LocalDate;
import java.util.Locale;
import java.util.Optional;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * A-01 회원가입(본인 확인 → 계정 연결), A-02 이메일 중복 확인, A-03 로그인, 로그인 세션 최신화.
 * 직원 정보는 인사가 먼저 등록하고(A-19), 직원은 받은 직원번호·초대 코드로 자기 계정만 만듭니다.
 * 주민등록번호는 가입 화면에서 받지 않음: 웹에서 주민번호로 본인 확인하는 것은 개인정보보호법상 피해야 하고,
 * 생년월일과 성별을 알면 나머지 자리를 대입해 볼 수 있어 본인 확인 수단으로 약함.
 */
@Profile("oracle")
@Service
public class AuthService implements SessionUserLookup {
    /** 없는 이메일로 로그인할 때도 bcrypt 비교를 한 번 해서, 응답 시간으로 가입 여부가 드러나지 않게 함 */
    private static final String DUMMY_HASH = "$2a$10$fgtkAlV0dTnx55d.18vgwe80Y96jMjhGFH7cVAMIozqZqDr2V3DMq";
    static final String IDENTITY_CODE = "SFR-001-03";
    static final String ACCOUNT_EXISTS_CODE = "SFR-001-04";
    static final String EXPIRED_CODE = "SFR-001-05";

    private final EmployeeMapper employeeMapper;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;

    public AuthService(EmployeeMapper employeeMapper, PasswordEncoder passwordEncoder, Clock clock) {
        this.employeeMapper = employeeMapper;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
    }

    /**
     * A-01 1단계. 직원번호·이름·초대 코드가 인사가 발급한 정보와 같은지 확인.
     *  - 없는 직원번호와 이름·초대 코드 불일치는 같은 400 (직원번호가 있는지 떠보지 못하게)
     *  - 일치했는데 만료됐으면 400 SFR-001-05 (인사에게 재발급 요청), 퇴직자면 403 SER-001
     *  - 이미 가입한 번호는 초대 코드가 지워져 있어 불일치와 같은 400. 동시에 두 번 가입하면 늦은 쪽 409 SFR-001-04
     */
    @Transactional(readOnly = true)
    public SignupVerifyResponse verify(SignupVerifyRequest request) {
        SignupTarget target = matchedTarget(request.checked());
        return new SignupVerifyResponse(target.employeeId(), target.employeeName(), target.hireDate(), target.jobGroup());
    }

    /**
     * A-01 2단계. 본인 확인을 다시 한 뒤 이메일·비밀번호를 연결.
     * "계정이 아직 없는가"와 저장은 조건부 UPDATE 한 문장이라, 같은 직원번호로 동시에 가입해도 한 번만 성공.
     */
    @Transactional
    public String signup(SignupRequest request) {
        String loginId = request.checkedLoginId();
        SignupTarget target = matchedTarget(request.identity().checked());
        if (employeeMapper.existsLoginId(loginId)) throw duplicateLoginId();
        try {
            if (employeeMapper.activateAccount(target.employeeId(), loginId, passwordEncoder.encode(request.password())) == 0) {
                throw accountExists();
            }
        } catch (DuplicateKeyException e) {
            throw translateDuplicate(e);
        }
        return target.employeeId();
    }

    private SignupTarget matchedTarget(SignupVerifyRequest req) {
        SignupTarget target = employeeMapper.findSignupTarget(req.employeeId());
        // 가입하면 초대 코드를 지우므로 이미 가입한 번호도 같은 400 (직원번호·이름만으로 가입 여부를 떠보지 못하게)
        boolean matches = target != null
            && target.employeeName().equals(req.employeeName())
            && InviteCode.matches(req.inviteCode(), target.inviteCodeHash());
        if (!matches) throw identityMismatch();
        if (CodeValues.RETIRED.equals(target.employmentStatus())) {
            throw new BusinessException("SER-001", HttpStatus.FORBIDDEN, "퇴직 처리된 직원은 가입할 수 없습니다.");
        }
        if (target.inviteExpiresAt().isBefore(LocalDate.now(clock))) {
            throw new BusinessException(EXPIRED_CODE, HttpStatus.BAD_REQUEST,
                "초대 코드가 " + target.inviteExpiresAt() + "에 만료되었습니다. 인사 담당자에게 재발급을 요청하세요.");
        }
        return target;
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
            return new BusinessException("DAR-002", HttpStatus.CONFLICT, "이미 등록된 주민등록번호입니다.");
        }
        return new BusinessException("DB_DUPLICATE", HttpStatus.CONFLICT, "이미 등록된 데이터입니다.");
    }

    private static BusinessException duplicateLoginId() {
        return new BusinessException(EmailPolicy.CODE, HttpStatus.CONFLICT, "이미 사용 중인 이메일입니다.");
    }

    private static BusinessException accountExists() {
        return new BusinessException(ACCOUNT_EXISTS_CODE, HttpStatus.CONFLICT,
            "이미 가입된 직원번호입니다. 로그인하거나, 비밀번호를 잊었다면 인사 담당자에게 초기화를 요청하세요.");
    }

    private static BusinessException identityMismatch() {
        return new BusinessException(IDENTITY_CODE, HttpStatus.BAD_REQUEST,
            "입력한 정보가 인사 등록 정보와 일치하지 않습니다. 직원번호·이름·초대 코드를 확인하세요. "
            + "이미 가입했다면 로그인하고, 코드를 잃어버렸다면 인사 담당자에게 재발급을 요청하세요.");
    }
}
