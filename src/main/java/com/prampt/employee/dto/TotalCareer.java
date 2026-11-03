package com.prampt.employee.dto;

/** 총 경력 표시. 개월 수가 NULL이면(퇴직자, AS-04) 둘 다 null. */
public final class TotalCareer {
    private TotalCareer() {}

    /** 27 → "2년 3개월", 5 → "5개월", 0 → "0개월" */
    public static String text(Integer months) {
        if (months == null) return null;
        int years = months / 12, rest = months % 12;
        if (years == 0) return rest + "개월";
        return rest == 0 ? years + "년" : years + "년 " + rest + "개월";
    }
}
