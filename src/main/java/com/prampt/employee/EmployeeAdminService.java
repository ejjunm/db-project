package com.prampt.employee;

import com.prampt.assignment.AssignmentRuleService;
import com.prampt.career.CareerMapper;
import com.prampt.career.CareerPolicy;
import com.prampt.career.CareerService;
import com.prampt.common.BusinessException;
import com.prampt.common.code.CodeValues;
import com.prampt.common.security.PasswordPolicy;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** 경영진 전용 직원 관리: A-13 검색, A-14 상세, A-15 인사정보, A-16 권한, A-17 비밀번호 초기화, A-18 퇴직 */
@Profile("oracle")
@Service
public class EmployeeAdminService {
    private final EmployeeMapper mapper;
    private final CareerMapper careerMapper;
    private final CareerService careerService;
    private final AssignmentRuleService assignmentRules;   // B 메서드 #3, #4
    private final RrnCipher rrnCipher;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;

    public EmployeeAdminService(EmployeeMapper mapper, CareerMapper careerMapper, CareerService careerService,
                                AssignmentRuleService assignmentRules, RrnCipher rrnCipher,
                                PasswordEncoder passwordEncoder, Clock clock) {
        this.mapper = mapper;
        this.careerMapper = careerMapper;
        this.careerService = careerService;
        this.assignmentRules = assignmentRules;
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
     * A-15 (SER-005). 바꿀 항목만 반영. 직원번호는 입사연도가 바뀌어도 그대로.
     *  - 직군을 개발 → 다른 직군으로: 끝나지 않은 투입이 있으면 409 DAR-008 (B #3)
     *  - 입사일자: 기존 경력 종료일이 새 입사일자보다 앞이어야 함 409 DAR-003,
     *              새 입사일자보다 먼저 시작한 투입이 있으면 409 DAR-005 (B #4)
     *  - 주민번호: 재암호화 + 해시 중복 확인 409 DAR-002
     */
    @Transactional
    public void updateHr(String employeeId, HrUpdateRequest request) {
        HrUpdateRequest req = request.checked();
        EmployeeLock current = mapper.lockForUpdate(employeeId);
        if (current == null) throw MeService.notFound();

        boolean leavesDevelopment = req.jobGroup() != null
            && CodeValues.DEVELOPER.equals(current.jobGroup())
            && !CodeValues.DEVELOPER.equals(req.jobGroup());
        if (leavesDevelopment && assignmentRules.hasOpenAssignment(employeeId)) {
            throw conflict("DAR-008", "끝나지 않은 투입이 있어 개발 외 직군으로 바꿀 수 없습니다. 투입을 먼저 정리하세요.");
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

    /** A-16. 본인 권한은 바꿀 수 없음 (경영진이 실수로 자기 권한을 내리면 되돌릴 사람이 없어질 수 있음) */
    @Transactional
    public void updateAuthLevel(String actorId, String employeeId, AuthLevelRequest req) {
        if (Objects.equals(actorId, employeeId)) throw conflict("SER-005", "본인 권한은 변경할 수 없습니다.");
        if (mapper.updateAuthLevel(employeeId, req.authLevel()) == 0) throw MeService.notFound();
    }

    /** A-17. SER-002 형식의 임시 비밀번호를 만들어 bcrypt로 저장하고, 응답으로 한 번만 보여 줌 */
    @Transactional
    public TempPasswordResponse resetPassword(String employeeId) {
        String temp = PasswordPolicy.generateTemporary();
        if (mapper.updatePassword(employeeId, passwordEncoder.encode(temp)) == 0) throw MeService.notFound();
        return new TempPasswordResponse(temp);
    }

    /**
     * A-18. 삭제하지 않고 상태만 변경 (DAR-018).
     * 끝나지 않은 투입이 있으면 퇴직 처리 거부 409 DAR-008 (미정 사항 #5 권장안, 팀 결정에 따라 변경 가능)
     */
    @Transactional
    public void updateStatus(String actorId, String employeeId, EmploymentStatusRequest req) {
        EmployeeLock current = mapper.lockForUpdate(employeeId);
        if (current == null) throw MeService.notFound();
        if (req.employmentStatus().equals(current.employmentStatus())) return;
        if (CodeValues.RETIRED.equals(req.employmentStatus())) {
            if (Objects.equals(actorId, employeeId)) throw conflict("SER-005", "본인을 퇴직 처리할 수 없습니다.");
            if (assignmentRules.hasOpenAssignment(employeeId)) {
                throw conflict("DAR-008", "끝나지 않은 투입이 있어 퇴직 처리할 수 없습니다. 투입을 먼저 정리하세요.");
            }
        }
        mapper.updateStatus(employeeId, req.employmentStatus());
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(code, HttpStatus.CONFLICT, message);
    }
}
