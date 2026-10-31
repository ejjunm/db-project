package com.prampt.common.code;

/**
 * 코드값 (공통 약속: 코드 정의서의 한글 값 그대로 주고받음, DB CHECK 값과 일치).
 * 정규식 상수라 @Pattern(regexp = ...)에 바로 쓸 수 있습니다.
 *
 * ⚠️ 권한·재직 여부는 분담표 기준으로 확정된 값입니다.
 *    학력·직군은 2차 산출물 코드 정의서가 확정되면 이 파일만 고치면 됩니다 (현재 가정값).
 */
public final class CodeValues {
    private CodeValues() {}

    public static final String MANAGER = "경영진";
    public static final String EMPLOYEE = "일반직원";
    public static final String AUTH_LEVEL = "^(일반직원|경영진)$";

    public static final String ACTIVE = "재직";
    public static final String RETIRED = "퇴직";
    public static final String EMPLOYMENT_STATUS = "^(재직|퇴직)$";

    /** 가정값: 과제 설명의 부서(개발, 마케팅, 경영관리, 연구개발). 코드 정의서 확정 후 수정. */
    public static final String DEVELOPER = "개발";
    public static final String JOB_GROUP = "^(개발|마케팅|경영관리|연구개발)$";

    /** 가정값. 코드 정의서 확정 후 수정 (DAR-017). */
    public static final String FINAL_EDUCATION = "^(고졸|전문학사|학사|석사|박사)$";
}
