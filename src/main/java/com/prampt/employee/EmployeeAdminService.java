package com.prampt.employee;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.career.CareerMapper;
import com.prampt.career.CareerPolicy;
import com.prampt.career.CareerService;
import com.prampt.common.BusinessException;
import com.prampt.common.auth.SessionUser;
import com.prampt.common.code.CodeValues;
import com.prampt.common.id.EmployeeIdService;
import com.prampt.common.security.InviteCode;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.Locale;
import java.util.Objects;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 인사관리·경영진 직원 관리: A-13 검색, A-14 상세, A-15 인사정보, A-16 권한, A-17 비밀번호 초기화, A-18 퇴직,
 * A-19 직원 등록(직원번호·초대 코드 발급), A-20 등록 취소, A-21 초대 코드 재발급.
 *
 * 관리자 계정 보호 (실제 사내 시스템의 권한 관리 원칙):
 *  - 권한 부여·회수는 경영진만 (컨트롤러 @ManagerOnly). 인사가 스스로 인사 담당자를 늘리거나 동료를 내보낼 수 없음
 *  - 인사관리는 관리자 계정(인사관리·경영진)의 비밀번호 초기화·재직 상태 변경·등록 취소를 할 수 없음:
 *    동료 인사 담당자나 임원의 비밀번호를 초기화해 그 계정으로 로그인하는 것을 막기 위함
 *  - 누구도 본인의 인사정보·권한·재직 상태를 직접 바꿀 수 없음 (본인 기록은 다른 담당자가 처리)
 */
@Profile("oracle")
@Service
public class EmployeeAdminService {
    /** 입사 예정자는 1년 이내만 미리 등록 */
    static final int MAX_DAYS_BEFORE_HIRE = 365;

    private final EmployeeMapper mapper;
    private final CareerMapper careerMapper;
    private final CareerService careerService;
    private final AssignmentRuleService assignmentRules;   // B 메서드 #3, #4
    private final EmployeeIdService employeeIdService;
    private final RrnCipher rrnCipher;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;

    public EmployeeAdminService(EmployeeMapper mapper, CareerMapper careerMapper, CareerService careerService,
                                AssignmentRuleService assignmentRules, EmployeeIdService employeeIdService,
                                RrnCipher rrnCipher, PasswordEncoder passwordEncoder, Clock clock) {
        this.mapper = mapper;
        this.careerMapper = careerMapper;
        this.careerService = careerService;
        this.assignmentRules = assignmentRules;
        this.employeeIdService = employeeIdService;
        this.rrnCipher = rrnCipher;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
    }

    /** A-13. 퇴직자 포함, 퇴직자 총 경력은 null (AS-04). 투입 등록 화면의 직원 선택에도 사용 (jobGroup=개발&status=재직) */
    @Transactional(readOnly = true)
    public List<EmployeeSummary> search(EmployeeSearchCondition cond) {
        return mapper.search(cond, LocalDate.now(clock)).stream()
            .map(row -> EmployeeSummary.of(row, rrnCipher.maskEncrypted(row.rrnEncrypted())))
            .toList();
    }

    /** A-14 */
    @Transactional(readOnly = true)
    public EmployeeDetail detail(String employeeId) {
        EmployeeRow row = mapper.findRow(employeeId, LocalDate.now(clock));
        if (row == null) throw MeService.notFound();
        return EmployeeDetail.of(row, rrnCipher.maskEncrypted(row.rrnEncrypted()),
            careerMapper.findByEmployee(employeeId), mapper.findSkills(employeeId));
    }

    /**
     * A-19. 입사(예정)자를 등록하고 직원번호와 회원가입 초대 코드를 발급. 채번과 INSERT가 한 트랜잭션이라 등록이 실패하면 번호도 되돌아감.
     * 초대 코드 원문은 응답으로 한 번만 보여 주고 DB에는 해시만. 같은 주민번호가 이미 있으면 409 DAR-002
     * (재입사는 기존 직원의 퇴직 되돌리기로 처리).
     */
    @Transactional
    public RegisteredEmployee register(RegisterEmployeeRequest request) {
        RegisterEmployeeRequest req = request.checked();
        if (req.hireDate().isAfter(LocalDate.now(clock).plusDays(MAX_DAYS_BEFORE_HIRE))) {
            throw new BusinessException("AS-16", HttpStatus.BAD_REQUEST, "입사 예정자는 입사일 1년 전부터 등록할 수 있습니다.");
        }
        String employeeId = employeeIdService.next(req.hireDate().getYear());
        String code = InviteCode.generate();
        LocalDate expiresAt = inviteExpiry();
        try {
            mapper.insertRegistered(employeeId, req.employeeName(), rrnCipher.encrypt(req.rrn()), rrnCipher.hash(req.rrn()),
                req.finalEducation(), req.hireDate(), req.jobGroup(), req.techGrade(), InviteCode.hash(code), expiresAt);
        } catch (DuplicateKeyException e) {
            String message = String.valueOf(e.getMostSpecificCause().getMessage()).toUpperCase(Locale.ROOT);
            if (message.contains("UQ_EMPLOYEE_RRNHASH")) {
                throw conflict("DAR-002", "이미 등록된 직원입니다(주민등록번호 중복). 재입사자는 기존 직원의 퇴직 처리를 되돌리세요.");
            }
            throw e;
        }
        return new RegisteredEmployee(employeeId, req.employeeName(), req.hireDate(), req.jobGroup(), code, expiresAt);
    }

    /**
     * A-21. 초대 코드를 잃어버렸거나 만료됐을 때 새로 발급. 이전 코드는 바로 못 쓰게 됨.
     * 가입한 직원 409 (비밀번호 초기화 사용), 퇴직자 409, 관리자 계정은 경영진만 403
     */
    @Transactional
    public InviteResponse reissueInvite(SessionUser actor, String employeeId) {
        EmployeeLock target = mapper.lockForUpdate(employeeId);
        if (target == null) throw MeService.notFound();
        if (target.hasAccount()) throw conflict("SER-002", "이미 가입한 직원입니다. 비밀번호를 잊었다면 비밀번호 초기화를 사용하세요.");
        if (CodeValues.RETIRED.equals(target.employmentStatus())) throw conflict("SER-001", "퇴직 처리된 직원에게는 초대 코드를 발급할 수 없습니다.");
        requireManagerForPrivileged(actor, target, "관리자 권한이 있는 계정의 초대 코드는 경영진만 발급할 수 있습니다.");
        String code = InviteCode.generate();
        LocalDate expiresAt = inviteExpiry();
        mapper.updateInvite(employeeId, InviteCode.hash(code), expiresAt);
        return new InviteResponse(employeeId, code, expiresAt);
    }

    private LocalDate inviteExpiry() {
        return LocalDate.now(clock).plusDays(InviteCode.VALID_DAYS);
    }

    /** A-20. 잘못 등록한 직원 취소. 아직 가입하지 않은 직원만 (가입한 직원은 퇴직 처리, DAR-018) */
    @Transactional
    public void cancelRegistration(SessionUser actor, String employeeId) {
        EmployeeLock current = mapper.lockForUpdate(employeeId);
        if (current == null) throw MeService.notFound();
        requireManagerForPrivileged(actor, current, "관리자 권한이 있는 직원의 등록은 경영진만 취소할 수 있습니다.");
        if (current.hasAccount()) {
            throw conflict("DAR-018", "이미 가입한 직원은 등록을 취소할 수 없습니다. 퇴직 처리하세요.");
        }
        mapper.deleteUnregistered(employeeId);
    }

    /**
     * A-15 (SER-005). 바꿀 항목만 반영. 직원번호는 입사연도가 바뀌어도 그대로.
     *  - 직군을 개발 → 다른 직군으로: 끝나지 않은 투입이 있으면 409 DAR-008 (B #3)
     *  - 인사관리 권한자는 경영관리 직군을 벗어날 수 없음 409 (CK_Employee_HrRole)
     *  - 입사일자: 기존 경력 종료일이 새 입사일자보다 앞이어야 함 409 DAR-003,
     *              새 입사일자보다 먼저 시작한 투입이 있으면 409 DAR-005 (B #4)
     *  - 주민번호: 재암호화 + 해시 중복 확인 409 DAR-002
     *  - 본인 인사정보는 바꿀 수 없음 409 (본인 기술등급·입사일을 스스로 고치지 못하게)
     */
    @Transactional
    public void updateHr(SessionUser actor, String employeeId, HrUpdateRequest request) {
        if (Objects.equals(actor.employeeId(), employeeId)) {
            throw conflict("SER-005", "본인의 인사정보는 직접 변경할 수 없습니다. 다른 인사 담당자에게 요청하세요.");
        }
        HrUpdateRequest req = request.checked();
        EmployeeLock current = mapper.lockForUpdate(employeeId);
        if (current == null) throw MeService.notFound();

        boolean leavesDevelopment = req.jobGroup() != null
            && CodeValues.DEVELOPER.equals(current.jobGroup())
            && !CodeValues.DEVELOPER.equals(req.jobGroup());
        if (leavesDevelopment && assignmentRules.hasOpenAssignment(employeeId)) {
            throw conflict("DAR-008", "끝나지 않은 투입이 있어 개발 외 직군으로 바꿀 수 없습니다. 투입을 먼저 정리하세요.");
        }
        if (req.jobGroup() != null && CodeValues.HR.equals(current.authLevel())
                && !CodeValues.HR_JOB_GROUP.equals(req.jobGroup())) {
            throw conflict("SER-005", "인사관리 권한은 경영관리 직군만 가질 수 있습니다. 권한을 먼저 일반직원으로 바꾸세요.");
        }

        if (req.hireDate() != null && !req.hireDate().equals(current.hireDate())) {
            CareerPolicy.validateNewHireDate(req.hireDate(), careerService.periods(employeeId));
            if (assignmentRules.hasAssignmentBefore(employeeId, req.hireDate())) {
                throw conflict("DAR-005", "새 입사일자보다 먼저 시작한 투입이 있습니다.");
            }
        }

        String encrypted = req.rrn() == null ? null : rrnCipher.encrypt(req.rrn());
        String hash = req.rrn() == null ? null : rrnCipher.hash(req.rrn());
        try {
            mapper.updateHr(employeeId, req.techGrade(), encrypted, hash, req.hireDate(), req.jobGroup());
        } catch (DuplicateKeyException e) {
            throw conflict("DAR-002", "이미 다른 직원이 사용 중인 주민등록번호입니다.");
        }
    }

    /**
     * A-16. 경영진만 (컨트롤러 @ManagerOnly, 서비스에서도 한 번 더 확인).
     * 본인 권한은 바꿀 수 없음 (실수로 자기 권한을 내리면 되돌릴 사람이 없어질 수 있음), 인사관리 권한은 경영관리 직군에게만.
     */
    @Transactional
    public void updateAuthLevel(SessionUser actor, String employeeId, AuthLevelRequest req) {
        if (!actor.isManager()) throw forbidden("권한 부여·회수는 경영진만 할 수 있습니다.");
        if (Objects.equals(actor.employeeId(), employeeId)) throw conflict("SER-005", "본인 권한은 변경할 수 없습니다.");
        EmployeeLock target = mapper.lockForUpdate(employeeId);
        if (target == null) throw MeService.notFound();
        if (CodeValues.HR.equals(req.authLevel()) && !CodeValues.HR_JOB_GROUP.equals(target.jobGroup())) {
            throw conflict("SER-005", "인사관리 권한은 경영관리 직군에게만 줄 수 있습니다.");
        }
        mapper.updateAuthLevel(employeeId, req.authLevel());
    }

    /** A-17. SER-002 형식의 임시 비밀번호를 만들어 bcrypt로 저장하고, 응답으로 한 번만 보여 줌 */
    @Transactional
    public TempPasswordResponse resetPassword(SessionUser actor, String employeeId) {
        EmployeeLock target = mapper.lockForUpdate(employeeId);
        if (target == null) throw MeService.notFound();
        if (!target.hasAccount()) throw conflict("SER-002", "아직 회원가입하지 않은 직원입니다. 직원번호를 전달해 가입하게 하세요.");
        requireManagerForPrivileged(actor, target, "인사관리·경영진 계정의 비밀번호는 경영진만 초기화할 수 있습니다.");
        String temp = PasswordPolicy.generateTemporary();
        mapper.updatePassword(employeeId, passwordEncoder.encode(temp));
        return new TempPasswordResponse(temp);
    }

    /**
     * A-18. 삭제하지 않고 상태만 변경 (DAR-018).
     * 끝나지 않은 투입이 있으면 퇴직 처리 거부 409 DAR-008 (미정 사항 #5 권장안, 팀 결정에 따라 변경 가능)
     */
    @Transactional
    public void updateStatus(SessionUser actor, String employeeId, EmploymentStatusRequest req) {
        EmployeeLock current = mapper.lockForUpdate(employeeId);
        if (current == null) throw MeService.notFound();
        if (req.employmentStatus().equals(current.employmentStatus())) return;
        requireManagerForPrivileged(actor, current, "인사관리·경영진 계정의 재직 상태는 경영진만 바꿀 수 있습니다.");
        if (CodeValues.RETIRED.equals(req.employmentStatus())) {
            if (Objects.equals(actor.employeeId(), employeeId)) throw conflict("SER-005", "본인을 퇴직 처리할 수 없습니다.");
            if (assignmentRules.hasOpenAssignment(employeeId)) {
                throw conflict("DAR-008", "끝나지 않은 투입이 있어 퇴직 처리할 수 없습니다. 투입을 먼저 정리하세요.");
            }
        }
        mapper.updateStatus(employeeId, req.employmentStatus());
    }

    /** 관리자 계정(인사관리·경영진)에 영향을 주는 작업은 경영진만 403 SER-005 */
    private static void requireManagerForPrivileged(SessionUser actor, EmployeeLock target, String message) {
        if (!actor.isManager() && !CodeValues.EMPLOYEE.equals(target.authLevel())) throw forbidden(message);
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(code, HttpStatus.CONFLICT, message);
    }

    private static BusinessException forbidden(String message) {
        return new BusinessException("SER-005", HttpStatus.FORBIDDEN, message);
    }
}
