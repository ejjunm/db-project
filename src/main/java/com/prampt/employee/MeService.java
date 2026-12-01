package com.prampt.employee;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.common.security.RrnCipher;
import com.prampt.employee.dto.*;
import java.time.Clock;
import java.time.LocalDate;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** 로그인한 본인 정보: A-05 조회, A-06 수정, A-07 비밀번호 변경, A-11·A-12 Skill */
@Profile("oracle")
@Service
public class MeService {
    private final EmployeeMapper mapper;
    private final RrnCipher rrnCipher;
    private final PasswordEncoder passwordEncoder;
    private final Clock clock;

    public MeService(EmployeeMapper mapper, RrnCipher rrnCipher, PasswordEncoder passwordEncoder, Clock clock) {
        this.mapper = mapper;
        this.rrnCipher = rrnCipher;
        this.passwordEncoder = passwordEncoder;
        this.clock = clock;
    }

    /** A-05. 주민번호는 마스킹, 총 경력은 계산값 (A-공통5) */
    @Transactional(readOnly = true)
    public MeResponse get(String employeeId) {
        EmployeeRow row = mapper.findRow(employeeId, LocalDate.now(clock));
        if (row == null) throw notFound();
        return MeResponse.of(row, rrnCipher.maskEncrypted(row.rrnEncrypted()), mapper.findSkills(employeeId));
    }

    /** A-06. 이름·학력만 (SER-003: 다른 필드는 JSON 단계에서 400) */
    @Transactional
    public MeResponse update(String employeeId, UpdateMeRequest req) {
        if (mapper.updateMe(employeeId, req.employeeName().strip(), req.finalEducation()) == 0) throw notFound();
        return get(employeeId);
    }

    /** A-07. 현재 비밀번호가 틀리면 400 (401이면 프론트가 세션 만료로 오해) */
    @Transactional
    public void changePassword(String employeeId, ChangePasswordRequest request) {
        ChangePasswordRequest req = request.checked();
        EmployeeLock me = mapper.lockForUpdate(employeeId);
        if (me == null) throw notFound();
        if (!passwordEncoder.matches(req.currentPassword(), me.password())) {
            throw new BusinessException("SER-002", HttpStatus.BAD_REQUEST, "현재 비밀번호가 올바르지 않습니다.");
        }
        mapper.updatePassword(employeeId, passwordEncoder.encode(req.newPassword()));
    }

    /** A-11. 이미 가진 기술 409. 없는 기술이나 다른 직원이 요청해 검토중인 기술은 404 */
    @Transactional
    public void addSkill(String employeeId, long skillId) {
        try {
            if (mapper.insertSkill(employeeId, skillId) == 0) {
                throw new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, "기술 목록에 없는 기술입니다.");
            }
        } catch (DuplicateKeyException e) {
            throw new BusinessException("SFR-002-03", HttpStatus.CONFLICT, "이미 등록한 기술입니다.");
        }
    }

    /** A-12. 가지고 있지 않은 기술이면 404. 본인이 요청한 검토중 기술을 빼서 보유자가 없어지면 요청도 철회 */
    @Transactional
    public void removeSkill(String employeeId, long skillId) {
        if (mapper.deleteSkill(employeeId, skillId) == 0) {
            throw new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, "보유한 기술이 아닙니다.");
        }
        mapper.deleteWithdrawnRequest(employeeId, skillId);
    }

    static BusinessException notFound() {
        return new BusinessException(ErrorCode.NOT_FOUND.name(), HttpStatus.NOT_FOUND, "직원을 찾을 수 없습니다.");
    }
}
