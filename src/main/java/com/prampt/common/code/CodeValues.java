package com.prampt.common.code;

/**
 * 코드값 (공통 약속: 코드 정의서의 한글 값 그대로 주고받음, DB CHECK 값과 일치).
 * 정규식 상수라 @Pattern(regexp = ...)에 바로 쓸 수 있습니다.
 *
 * ⚠️ 권한·재직 여부는 분담표 기준으로 확정된 값입니다.
 *    코드값을 변경할 때는 DB CHECK 제약과 요청 DTO 검증을 함께 맞춥니다.
 */
public final class CodeValues {
    private CodeValues() {}

    /**
     * 권한 3단계. 경영진(임원)은 모든 기능, 인사관리(경영지원실 인사 담당)는 일반직원 기능 + 인사 업무.
     * 인사관리는 경영관리 직군만 가질 수 있음 (CK_Employee_HrRole).
     */
    public static final String MANAGER = "경영진";
    public static final String HR = "인사관리";
    public static final String EMPLOYEE = "일반직원";
    public static final String AUTH_LEVEL = "^(일반직원|인사관리|경영진)$";
    /** 인사관리 권한을 받을 수 있는 직군 */
    public static final String HR_JOB_GROUP = "경영관리";

    public static final String ACTIVE = "재직";
    public static final String RETIRED = "퇴직";
    public static final String EMPLOYMENT_STATUS = "^(재직|퇴직)$";

    /** 직군 (CK_Employee_JobGroup). 개발만 프로젝트 투입 가능. */
    public static final String DEVELOPER = "개발";
    public static final String JOB_GROUP = "^(개발|마케팅|경영관리|연구개발)$";

    /** DB의 CK_Employee_FinalEducation과 동일한 값 (DAR-017). */
    public static final String FINAL_EDUCATION = "^(고졸 이하|전문학사|학사|석사|박사)$";

    /** 기술등급 (CK_Employee_TechGrade). 인사·경영진이 부여하며 그전에는 NULL. */
    public static final String TECH_GRADE = "^(초급|중급|고급|특급)$";

    /** 기술 분류. 앞의 넷은 개발, 다음 넷은 마케팅·연구개발·경영관리 직군용 (CK_Skill_Category). */
    public static final String SKILL_CATEGORY = "^(언어|프레임워크|DBMS|도구|디자인·편집|마케팅|연구·분석|경영지원|기타)$";
    /** 기술 상태 (CK_Skill_Status). 검토중은 요청한 직원 본인에게만 보임. */
    public static final String SKILL_APPROVED = "승인";
    public static final String SKILL_PENDING = "검토중";
    public static final String EVALUATION_TYPE = "^(고객|PM|동료)$";
}
