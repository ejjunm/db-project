package com.prampt.skill.dto;

import com.prampt.common.BusinessException;
import com.prampt.common.code.CodeValues;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import java.time.LocalDate;
import org.springframework.http.HttpStatus;

/** 기술 요청·검토 (SFR-002-03 확장). 목록 조회 결과는 {@link SkillDto} */
public final class SkillDtos {
    private SkillDtos() {}

    public static final String CODE = "SFR-002-03";
    /** 한글·영문·숫자로 시작하고, 기술명에 흔한 기호(. + # / · - ( ) &)만 허용. 30자 이내 */
    private static final String NAME = "^[가-힣A-Za-z0-9][가-힣A-Za-z0-9 .+#/·()&-]{0,29}$";

    /** 공백을 하나로 줄이고 앞뒤를 자른 뒤 형식 검사 */
    public static String cleanName(String raw) {
        String name = raw == null ? "" : raw.strip().replaceAll("\\s+", " ");
        if (!name.matches(NAME)) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST,
                "기술명은 30자 이내의 한글·영문·숫자로 입력하세요 (. + # / · - ( ) & 사용 가능).");
        }
        return name;
    }

    /** 직원의 새 기술 요청, 인사의 직접 추가 */
    public record SkillInput(@NotBlank String skillName,
                             @NotBlank @Pattern(regexp = CodeValues.SKILL_CATEGORY) String category) {
        public SkillInput checked() { return new SkillInput(cleanName(skillName), category); }
    }

    /** 인사 검토: 이름·분류 수정(선택) + 승인 여부 */
    public record SkillReview(String skillName,
                              @Pattern(regexp = CodeValues.SKILL_CATEGORY) String category,
                              Boolean approve) {
        public SkillReview checked() {
            if (skillName == null && category == null && !Boolean.TRUE.equals(approve)) {
                throw new BusinessException(CODE, HttpStatus.BAD_REQUEST, "바꿀 이름·분류 또는 승인 여부를 보내세요.");
            }
            return new SkillReview(skillName == null ? null : cleanName(skillName), category, approve);
        }
    }

    public record MergeInput(@NotNull Long targetSkillId) {}

    /** 기술 요청 결과. existing = 같은 이름의 기술이 이미 있어 새로 만들지 않고 그 기술을 연결함 */
    public record RequestResult(Long skillId, String skillName, String category, String status, boolean existing) {}

    /** 인사 검토 목록 한 줄 */
    public record PendingSkill(Long skillId, String skillName, String category, String requestedBy,
                               String requestedByName, String requestedByJobGroup, LocalDate createdAt,
                               int holderCount) {}

    /** 잠근 기술 행 */
    public record SkillRow(Long skillId, String skillName, String category, String status, String requestedBy) {
        public boolean pending() { return CodeValues.SKILL_PENDING.equals(status); }
    }

    /** JDBC가 반환하는 IDENTITY 값을 받는 내부 쓰기 객체 */
    public static class SkillWrite {
        public Long skillId;
        public String skillName;
        public String category;
        public String status;
        public String requestedBy;
        public SkillWrite(String skillName, String category, String status, String requestedBy) {
            this.skillName = skillName; this.category = category; this.status = status; this.requestedBy = requestedBy;
        }
    }
}
