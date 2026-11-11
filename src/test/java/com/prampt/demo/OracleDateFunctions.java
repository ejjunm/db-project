package com.prampt.demo;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;

/** H2에 없는 MONTHS_BETWEEN의 날짜 전용 테스트 대역. Oracle 실행 검증을 대신하지 않는다.
 * Gregorian/자정 날짜만 지원한다. 원본 규칙:
 * https://docs.oracle.com/database/121/SQLRF/functions114.htm
 */
public final class OracleDateFunctions {
    private OracleDateFunctions() {}
    public static BigDecimal monthsBetween(LocalDate first, LocalDate second) {
        if (first == null || second == null) return null;
        int months = (first.getYear() - second.getYear()) * 12 + first.getMonthValue() - second.getMonthValue();
        if (first.getDayOfMonth() == second.getDayOfMonth()
                || (first.getDayOfMonth() == first.lengthOfMonth() && second.getDayOfMonth() == second.lengthOfMonth()))
            return BigDecimal.valueOf(months);
        return BigDecimal.valueOf(months).add(BigDecimal.valueOf(first.getDayOfMonth() - second.getDayOfMonth())
                .divide(BigDecimal.valueOf(31), 16, RoundingMode.HALF_UP));
    }
}
