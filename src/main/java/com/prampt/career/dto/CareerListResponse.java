package com.prampt.career.dto;

import com.prampt.employee.dto.TotalCareer;
import java.util.List;

/** A-08 내 경력 목록 + 입사 전 경력 합계 */
public record CareerListResponse(List<CareerItem> careers, int priorCareerMonths, String priorCareer) {
    public static CareerListResponse of(List<CareerItem> careers, int months) {
        return new CareerListResponse(careers, months, TotalCareer.text(months));
    }
}
