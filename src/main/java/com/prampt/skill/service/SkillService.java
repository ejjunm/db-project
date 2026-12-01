package com.prampt.skill.service;

import com.prampt.common.BusinessException;
import com.prampt.common.ErrorCode;
import com.prampt.common.code.CodeValues;
import com.prampt.skill.dto.SkillDtos;
import com.prampt.skill.dto.SkillDtos.*;
import com.prampt.skill.mapper.SkillMapper;
import java.util.List;
import org.springframework.context.annotation.Profile;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * 기술 요청·검토. 기술 목록은 투입 인력 검색의 기준이라 아무나 바로 추가하지 않고,
 * 직원 요청 → 본인 프로필에는 즉시 반영(검토중) → 인사가 승인·병합·반려한 뒤 공용 목록에 공개.
 */
@Service
@Profile("oracle")
@Transactional(readOnly = true)
public class SkillService {
    /** 한 사람이 동시에 검토를 기다릴 수 있는 요청 수 (무분별한 등록 방지) */
    static final int MAX_PENDING_PER_EMPLOYEE = 3;

    private final SkillMapper mapper;
    public SkillService(SkillMapper mapper) { this.mapper = mapper; }

    public List<PendingSkill> pending() { return mapper.findPending(); }

    /**
     * 직원의 새 기술 요청. 같은 이름(대소문자·공백 무시)이 이미 있으면 새로 만들지 않고 그 기술을 연결:
     * 승인된 기술이면 그대로 추가, 다른 직원이 요청해 검토중이면 같은 요청에 합류.
     */
    @Transactional
    public RequestResult request(String employeeId, SkillInput input) {
        SkillInput in = input.checked();
        SkillRow existing = mapper.findByNormName(in.skillName());
        if (existing != null) {
            link(employeeId, existing.skillId());
            return new RequestResult(existing.skillId(), existing.skillName(), existing.category(), existing.status(), true);
        }
        if (mapper.countPendingRequestedBy(employeeId) >= MAX_PENDING_PER_EMPLOYEE) {
            throw conflict("검토를 기다리는 기술 요청이 " + MAX_PENDING_PER_EMPLOYEE + "건 있습니다. 인사 검토가 끝난 뒤 다시 요청하세요.");
        }
        SkillWrite value = new SkillWrite(in.skillName(), in.category(), CodeValues.SKILL_PENDING, employeeId);
        try {
            mapper.insert(value);
        } catch (DuplicateKeyException e) {
            throw conflict("방금 같은 이름의 기술이 등록되었습니다. 다시 시도하세요.");
        }
        link(employeeId, value.skillId);
        return new RequestResult(value.skillId, in.skillName(), in.category(), CodeValues.SKILL_PENDING, false);
    }

    /** 인사가 직접 추가 (바로 승인) */
    @Transactional
    public long create(SkillInput input) {
        SkillInput in = input.checked();
        SkillRow existing = mapper.findByNormName(in.skillName());
        if (existing != null) throw conflict("이미 있는 기술입니다: " + existing.skillName());
        SkillWrite value = new SkillWrite(in.skillName(), in.category(), CodeValues.SKILL_APPROVED, null);
        try {
            mapper.insert(value);
        } catch (DuplicateKeyException e) {
            throw conflict("이미 있는 기술입니다.");
        }
        return value.skillId;
    }

    /** 이름·분류 수정, 검토중 → 승인 */
    @Transactional
    public void review(long skillId, SkillReview input) {
        SkillReview in = input.checked();
        SkillRow skill = require(skillId);
        if (in.skillName() != null) {
            SkillRow same = mapper.findByNormName(in.skillName());
            if (same != null && !same.skillId().equals(skillId)) {
                throw conflict("같은 이름의 기술이 이미 있습니다: " + same.skillName() + ". 병합하세요.");
            }
        }
        String status = Boolean.TRUE.equals(in.approve()) && skill.pending() ? CodeValues.SKILL_APPROVED : null;
        try {
            mapper.update(skillId, in.skillName(), in.category(), status);
        } catch (DuplicateKeyException e) {
            throw conflict("같은 이름의 기술이 이미 있습니다.");
        }
    }

    /**
     * 같은 기술을 하나로 합침 (예: 요청된 '스프링부트' → 'Spring Boot').
     * 보유자 옮기기 → 원래 연결 삭제 → 기술 삭제를 한 트랜잭션으로 처리해 중간에 실패해도 보유 기술이 사라지지 않음.
     */
    @Transactional
    public int merge(long sourceId, MergeInput input) {
        long targetId = input.targetSkillId();
        if (sourceId == targetId) throw conflict("같은 기술끼리는 병합할 수 없습니다.");
        // 승인된 기술끼리 합치면 공용 목록이 바뀌므로 막음 (검토중 요청을 기존 기술로 합치는 용도)
        if (!require(sourceId).pending()) throw conflict("검토중인 기술 요청만 병합할 수 있습니다.");
        SkillRow target = mapper.lock(targetId);
        if (target == null) throw new BusinessException(ErrorCode.NOT_FOUND);
        if (target.pending()) throw conflict("승인된 기술로만 병합할 수 있습니다. 대상 기술을 먼저 승인하세요.");
        int moved = mapper.copyHolders(sourceId, targetId);
        mapper.deleteHolders(sourceId);
        mapper.delete(sourceId);
        return moved;
    }

    /** 검토중 기술은 반려(연결과 함께 삭제), 승인된 기술은 보유자가 없을 때만 삭제 */
    @Transactional
    public void delete(long skillId) {
        SkillRow skill = require(skillId);
        if (skill.pending()) {
            mapper.deleteHolders(skillId);
        } else if (mapper.countHolders(skillId) > 0) {
            throw conflict("이 기술을 등록한 직원이 있어 삭제할 수 없습니다. 같은 기술이 있다면 병합하세요.");
        }
        mapper.delete(skillId);
    }

    private void link(String employeeId, long skillId) {
        try {
            mapper.linkEmployee(employeeId, skillId);
        } catch (DuplicateKeyException e) {
            throw conflict("이미 등록한 기술입니다.");
        }
    }

    private SkillRow require(long skillId) {
        SkillRow skill = mapper.lock(skillId);
        if (skill == null) throw new BusinessException(ErrorCode.NOT_FOUND);
        return skill;
    }

    private static BusinessException conflict(String message) {
        return new BusinessException(SkillDtos.CODE, HttpStatus.CONFLICT, message);
    }
}
