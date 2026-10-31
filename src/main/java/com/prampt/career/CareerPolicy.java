package com.prampt.career;

import com.prampt.common.BusinessException;
import java.time.LocalDate;
import java.util.List;
import java.util.Objects;
import org.springframework.http.HttpStatus;

/**
 * 경력 규칙 (DAR-003). DB 없이 검사할 수 있는 부분입니다.
 * 서비스에서: 본인의 기존 경력 목록을 조회한 뒤 {@link #validate}에 넘기면 됩니다 (A-09 등록, A-10 수정, A-15 입사일자 변경).
 */
public final class CareerPolicy {
    public static final String CODE = "DAR-003";
    private CareerPolicy() {}

    /** 경력 기간. 수정할 때 자기 행을 겹침 비교에서 빼기 위해 careerId를 둡니다 (새 경력은 null). */
    public record Period(Long careerId, LocalDate startDate, LocalDate endDate) {}

    /**
     * @param target   새로 등록하거나 수정하려는 경력
     * @param hireDate 본인 입사일자
     * @param others   본인의 기존 경력 전체 (수정 시 자기 행이 섞여 있어도 careerId로 제외)
     */
    public static void validate(Period target, LocalDate hireDate, List<Period> others) {
        if (target.startDate() == null || target.endDate() == null) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST, "경력 시작일과 종료일을 입력하세요.");
        }
        if (target.startDate().isAfter(target.endDate())) {
            throw new BusinessException(CODE, HttpStatus.BAD_REQUEST, "경력 시작일은 종료일보다 늦을 수 없습니다.");
        }
        if (hireDate != null && !target.endDate().isBefore(hireDate)) {
            throw new BusinessException(CODE, HttpStatus.CONFLICT, "입사 전 경력만 등록할 수 있습니다. 종료일은 입사일자보다 앞이어야 합니다.");
        }
        for (Period other : others) {
            if (target.careerId() != null && Objects.equals(target.careerId(), other.careerId())) continue;
            if (overlaps(target, other)) {
                throw new BusinessException(CODE, HttpStatus.CONFLICT, "다른 경력과 기간이 겹칩니다.");
            }
        }
    }

    /** A-15 입사일자 변경: 기존 경력 종료일이 모두 새 입사일자보다 앞이어야 함. */
    public static void validateNewHireDate(LocalDate newHireDate, List<Period> careers) {
        for (Period c : careers) {
            if (!c.endDate().isBefore(newHireDate)) {
                throw new BusinessException(CODE, HttpStatus.CONFLICT, "입사일자를 바꾸면 입사 이후로 넘어가는 경력이 생깁니다.");
            }
        }
    }

    /** 양 끝 날짜 포함 비교: 한 경력의 종료일과 다른 경력의 시작일이 같은 날이어도 겹침. */
    static boolean overlaps(Period a, Period b) {
        return !a.startDate().isAfter(b.endDate()) && !b.startDate().isAfter(a.endDate());
    }
}
