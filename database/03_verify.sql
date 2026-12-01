-- ============================================================
-- MJU Database Project
-- File: 03_verify.sql
-- DBMS: Oracle 12c+
-- Purpose:
--   1) Verify that the schema was created correctly
--   2) Verify that seed data was loaded correctly
--   3) Check important project queries
--   4) Check major declarative constraints safely
--
-- Assumption:
--   This file is executed after:
--     01_create_tables.sql
--     02_insert_data.sql
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
PROMPT ============================================================
PROMPT [A] TABLE / CONSTRAINT / INDEX CHECK
PROMPT ============================================================

-- ------------------------------------------------------------
-- A-1. Check the 11 required tables
-- Expected: 11 rows
-- ------------------------------------------------------------
SELECT table_name
FROM user_tables
WHERE table_name IN (
    'EMPLOYEE',
    'SKILL',
    'IDCOUNTER',
    'CUSTOMER',
    'CAREER',
    'EMPLOYEESKILL',
    'CUSTOMERCONTACT',
    'PROJECT',
    'PARTICIPATION',
    'ASSIGNMENT',
    'EVALUATION'
)
ORDER BY table_name;


-- ------------------------------------------------------------
-- A-2. Check constraints
-- Expected: STATUS = ENABLED
-- Constraint types:
--   P = Primary Key
--   R = Foreign Key
--   U = Unique
--   C = Check / Not Null
-- ------------------------------------------------------------
SELECT
    table_name,
    constraint_name,
    constraint_type,
    status
FROM user_constraints
WHERE table_name IN (
    'EMPLOYEE',
    'SKILL',
    'IDCOUNTER',
    'CUSTOMER',
    'CAREER',
    'EMPLOYEESKILL',
    'CUSTOMERCONTACT',
    'PROJECT',
    'PARTICIPATION',
    'ASSIGNMENT',
    'EVALUATION'
)
ORDER BY table_name, constraint_type, constraint_name;


-- ------------------------------------------------------------
-- A-3. Check indexes
-- ------------------------------------------------------------
SELECT
    table_name,
    index_name,
    uniqueness
FROM user_indexes
WHERE table_name IN (
    'EMPLOYEE',
    'SKILL',
    'IDCOUNTER',
    'CUSTOMER',
    'CAREER',
    'EMPLOYEESKILL',
    'CUSTOMERCONTACT',
    'PROJECT',
    'PARTICIPATION',
    'ASSIGNMENT',
    'EVALUATION'
)
ORDER BY table_name, index_name;


PROMPT ============================================================
PROMPT [B] SEED DATA COUNT CHECK
PROMPT ============================================================

-- Expected values are based on 02_insert_data.sql.

-- 초기 시드 적재 직후의 예상 건수와 실제 건수 비교
-- 앱에서 데이터를 추가하거나 삭제한 이후에는 건수가 달라질 수 있습니다.
WITH SeedCounts AS (
    SELECT 'Employee' AS TableName,
           108 AS ExpectedCount, COUNT(*) AS ActualCount
    FROM Employee
    UNION ALL
    SELECT 'Skill', 81, COUNT(*) FROM Skill
    UNION ALL
    SELECT 'IdCounter', 20, COUNT(*) FROM IdCounter
    UNION ALL
    SELECT 'Customer', 14, COUNT(*) FROM Customer
    UNION ALL
    SELECT 'Career', 96, COUNT(*) FROM Career
    UNION ALL
    SELECT 'EmployeeSkill', 683, COUNT(*) FROM EmployeeSkill
    UNION ALL
    SELECT 'CustomerContact', 26, COUNT(*) FROM CustomerContact
    UNION ALL
    SELECT 'Project', 52, COUNT(*) FROM Project
    UNION ALL
    SELECT 'Participation', 338, COUNT(*) FROM Participation
    UNION ALL
    SELECT 'Assignment', 402, COUNT(*) FROM Assignment
    UNION ALL
    SELECT 'Evaluation', 582, COUNT(*) FROM Evaluation
)
SELECT
    TableName,
    ExpectedCount,
    ActualCount,
    CASE
        WHEN ExpectedCount = ActualCount THEN 'PASS'
        ELSE 'FAIL'
    END AS CheckResult
FROM SeedCounts
ORDER BY TableName;


PROMPT ============================================================
PROMPT [C] EMPLOYEE / HR DATA CHECK
PROMPT ============================================================

-- ------------------------------------------------------------
-- C-1. Employee summary
-- ------------------------------------------------------------
SELECT
    EmployeeID,
    EmployeeName,
    LoginID,
    JobGroup,
    AuthLevel,
    TechGrade,
    EmploymentStatus,
    HireDate
FROM Employee
ORDER BY EmployeeID;


-- ------------------------------------------------------------
-- C-2. Active vs retired employees
-- 예상: 재직 100 / 퇴직 8
-- ------------------------------------------------------------
SELECT
    EmploymentStatus,
    COUNT(*) AS EmployeeCount
FROM Employee
GROUP BY EmploymentStatus
ORDER BY EmploymentStatus;

-- ------------------------------------------------------------
-- C-2b. 회사 규모 가정 확인 (프로젝트 가이드: 직원 100명 중 개발 70명)
-- 예상(재직): 개발 70 / 경영관리 13 / 마케팅 9 / 연구개발 8
-- ------------------------------------------------------------
SELECT
    JobGroup,
    COUNT(*) AS ActiveCount
FROM Employee
WHERE EmploymentStatus = '재직'
GROUP BY JobGroup
ORDER BY ActiveCount DESC, JobGroup;

-- 개발 직군 기술등급 분포 (예상: 중급 25 / 초급 19 / 고급 16 / 특급 8 / 미부여 2)
SELECT
    NVL(TechGrade, '미부여') AS TechGrade,
    COUNT(*) AS DeveloperCount
FROM Employee
WHERE EmploymentStatus = '재직'
  AND JobGroup = '개발'
GROUP BY TechGrade
ORDER BY DeveloperCount DESC;


-- ------------------------------------------------------------
-- C-3. 권한별 계정
-- 예상: 경영진 5 (임원) / 인사관리 2 (경영지원실 인사 담당, 경영관리 직군) / 나머지 일반직원
-- ------------------------------------------------------------
SELECT
    AuthLevel,
    EmployeeID,
    EmployeeName,
    JobGroup
FROM Employee
WHERE AuthLevel IN ('경영진', '인사관리')
ORDER BY AuthLevel, EmployeeID;

-- ------------------------------------------------------------
-- C-3b. 사번만 발급되고 아직 회원가입하지 않은 직원
-- 예상: 20260010 정성우 1명 (초대 코드 만료일 2026-12-31)
-- ------------------------------------------------------------
SELECT
    EmployeeID,
    EmployeeName,
    HireDate,
    JobGroup,
    InviteExpiresAt
FROM Employee
WHERE LoginID IS NULL
ORDER BY EmployeeID;

-- ------------------------------------------------------------
-- C-3c. 기술 분류별 개수와 검토 대기 기술
-- 예상: 승인 78 / 검토중 3 (CapCut·Jupyter Notebook·자바스크립트)
-- ------------------------------------------------------------
SELECT
    Category,
    Status,
    COUNT(*) AS SkillCount
FROM Skill
GROUP BY Category, Status
ORDER BY Status, Category;

SELECT
    s.SkillName,
    s.Category,
    e.EmployeeName AS RequestedBy
FROM Skill s
JOIN Employee e
  ON e.EmployeeID = s.RequestedBy
WHERE s.Status = '검토중'
ORDER BY s.SkillID;

-- 직군별 기술 보유 인원 (예상: 정성우를 뺀 재직 직원 모두 1개 이상)
SELECT
    e.JobGroup,
    COUNT(DISTINCT e.EmployeeID) AS EmployeesWithSkill
FROM Employee e
JOIN EmployeeSkill es
  ON es.EmployeeID = e.EmployeeID
WHERE e.EmploymentStatus = '재직'
GROUP BY e.JobGroup
ORDER BY e.JobGroup;


-- ------------------------------------------------------------
-- C-4. Employee skills
-- ------------------------------------------------------------
SELECT
    e.EmployeeID,
    e.EmployeeName,
    s.SkillName,
    s.Category
FROM Employee e
JOIN EmployeeSkill es
  ON es.EmployeeID = e.EmployeeID
JOIN Skill s
  ON s.SkillID = es.SkillID
ORDER BY e.EmployeeID, s.Category, s.SkillName;


-- ------------------------------------------------------------
-- C-5. External career history
-- ------------------------------------------------------------
SELECT
    e.EmployeeID,
    e.EmployeeName,
    c.CompanyName,
    c.RoleDescription,
    c.StartDate,
    c.EndDate
FROM Career c
JOIN Employee e
  ON e.EmployeeID = c.EmployeeID
ORDER BY e.EmployeeID, c.StartDate;


PROMPT ============================================================
PROMPT [D] CUSTOMER / PROJECT DATA CHECK
PROMPT ============================================================

-- ------------------------------------------------------------
-- D-1. Customer and contacts
-- ------------------------------------------------------------
SELECT
    c.CustomerName,
    cc.ContactName,
    cc.ContactInfo
FROM Customer c
LEFT JOIN CustomerContact cc
  ON cc.CustomerID = c.CustomerID
ORDER BY c.CustomerName, cc.ContactName;


-- ------------------------------------------------------------
-- D-2. Project list with derived status
--
-- Fixed demo date is used so results are reproducible.
-- Demo date: 2026-12-10 (최종 시연일)
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    c.CustomerName,
    p.StartDate,
    p.EndDate,
    p.SuspendDate,
    CASE
        WHEN DATE '2026-12-10' < p.StartDate
            THEN '예정'
        WHEN DATE '2026-12-10' <= NVL(p.SuspendDate, p.EndDate)
            THEN '수행 중'
        WHEN p.SuspendDate IS NOT NULL
            THEN '중단'
        ELSE '종료'
    END AS DerivedStatus
FROM Project p
JOIN Customer c
  ON c.CustomerID = p.CustomerID
ORDER BY p.ProjectID;


-- ------------------------------------------------------------
-- D-3. Projects active on demo date
-- 예상 결과 12건 (월 평균 10개 안팎 동시 수행 가정):
--   P2026001~P2026003(연간 운영·유지보수), P2026008, P2026011~P2026018
-- ------------------------------------------------------------
SELECT
    ProjectID,
    ProjectName,
    StartDate,
    EndDate,
    SuspendDate
FROM Project
WHERE StartDate <= DATE '2026-12-10'
  AND DATE '2026-12-10' <= NVL(SuspendDate, EndDate)
ORDER BY ProjectID;

-- ------------------------------------------------------------
-- D-4. 데이터 기준일과 최종 시연일의 프로젝트 상태 비교
-- 두 날짜 사이에 착수·종료 경계를 두지 않았으므로 결과가 같아야 함
-- 날짜별 예상: 수행 중 12건, 종료 35건, 중단 2건, 예정 3건
-- ------------------------------------------------------------
WITH DemoDates AS (
    SELECT DATE '2026-11-25' AS DemoDate FROM dual
    UNION ALL
    SELECT DATE '2026-12-10' FROM dual
),
ExpectedStates AS (
    SELECT '수행 중' AS ProjectStatus, 12 AS ExpectedCount FROM dual
    UNION ALL
    SELECT '종료', 35 FROM dual
    UNION ALL
    SELECT '중단', 2 FROM dual
    UNION ALL
    SELECT '예정', 3 FROM dual
),
ProjectStates AS (
    SELECT
        d.DemoDate,
        p.ProjectID,
        CASE
            WHEN d.DemoDate < p.StartDate THEN '예정'
            WHEN d.DemoDate <= NVL(p.SuspendDate, p.EndDate)
                THEN '수행 중'
            WHEN p.SuspendDate IS NOT NULL THEN '중단'
            ELSE '종료'
        END AS ProjectStatus
    FROM DemoDates d
    CROSS JOIN Project p
)
SELECT
    TO_CHAR(d.DemoDate, 'YYYY-MM-DD') AS DemoDate,
    e.ProjectStatus,
    e.ExpectedCount,
    COUNT(s.ProjectID) AS ActualCount,
    CASE
        WHEN COUNT(s.ProjectID) = e.ExpectedCount THEN 'PASS'
        ELSE 'FAIL'
    END AS CheckResult
FROM DemoDates d
CROSS JOIN ExpectedStates e
LEFT JOIN ProjectStates s
    ON s.DemoDate = d.DemoDate
   AND s.ProjectStatus = e.ProjectStatus
GROUP BY d.DemoDate, e.ProjectStatus, e.ExpectedCount
ORDER BY d.DemoDate, e.ProjectStatus;

PROMPT ============================================================
PROMPT [E] PARTICIPATION / ASSIGNMENT CHECK
PROMPT ============================================================

-- ------------------------------------------------------------
-- E-1. Full assignment history
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    e.EmployeeID,
    e.EmployeeName,
    a.Role,
    a.AssignStartDate,
    a.AssignEndDate
FROM Assignment a
JOIN Employee e
  ON e.EmployeeID = a.EmployeeID
JOIN Project p
  ON p.ProjectID = a.ProjectID
ORDER BY p.ProjectID, a.AssignStartDate, e.EmployeeID, a.Role;


-- ------------------------------------------------------------
-- E-2. Current assigned employees per project on demo date
-- 투입 인원 합계 50명 (개발 70명 중 약 70%, 나머지는 투입 대기 또는 12월 중순 이후 투입 예정)
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    COUNT(DISTINCT a.EmployeeID) AS CurrentEmployeeCount
FROM Project p
JOIN Assignment a
  ON a.ProjectID = p.ProjectID
WHERE DATE '2026-12-10'
      BETWEEN a.AssignStartDate AND a.AssignEndDate
GROUP BY p.ProjectID, p.ProjectName
ORDER BY p.ProjectID;


-- ------------------------------------------------------------
-- E-3. Current employees and roles for active project P2026012
-- 예상: 11행 (같은 이름 김지훈 2명은 직원번호로 구분)
-- ------------------------------------------------------------
SELECT
    e.EmployeeID,
    e.EmployeeName,
    a.Role,
    a.AssignStartDate,
    a.AssignEndDate
FROM Assignment a
JOIN Employee e
  ON e.EmployeeID = a.EmployeeID
WHERE a.ProjectID = 'P2026012'
  AND DATE '2026-12-10'
      BETWEEN a.AssignStartDate AND a.AssignEndDate
ORDER BY a.Role, e.EmployeeID;


-- ------------------------------------------------------------
-- E-4. Employee project history
-- Example employee: 20210004 (한지원, 한 프로젝트에서 직무가 설계자 → 프로그래머로 바뀌는 사례 포함: P2024021, P2026010)
-- ------------------------------------------------------------
SELECT
    e.EmployeeID,
    e.EmployeeName,
    p.ProjectID,
    p.ProjectName,
    a.Role,
    a.AssignStartDate,
    a.AssignEndDate
FROM Assignment a
JOIN Employee e
  ON e.EmployeeID = a.EmployeeID
JOIN Project p
  ON p.ProjectID = a.ProjectID
WHERE a.EmployeeID = '20210004'
ORDER BY a.AssignStartDate, p.ProjectID;


-- ------------------------------------------------------------
-- E-5. PM of each project
-- ------------------------------------------------------------
SELECT
    a.ProjectID,
    p.ProjectName,
    e.EmployeeID AS PMEmployeeID,
    e.EmployeeName AS PMName,
    a.AssignStartDate,
    a.AssignEndDate
FROM Assignment a
JOIN Employee e
  ON e.EmployeeID = a.EmployeeID
JOIN Project p
  ON p.ProjectID = a.ProjectID
WHERE a.Role = 'PM'
ORDER BY a.ProjectID;


PROMPT ============================================================
PROMPT [F] EVALUATION CHECK
PROMPT ============================================================

-- ------------------------------------------------------------
-- F-1. Evaluation data
-- ------------------------------------------------------------
SELECT
    ev.EvaluationID,
    ev.ProjectID,
    ev.EvaluationType,
    ev.EvaluateeEmployeeID,
    ee.EmployeeName AS EvaluateeName,
    ev.EvaluatorEmployeeID,
    evaluator.EmployeeName AS EvaluatorEmployeeName,
    ev.EvaluatorContactID,
    cc.ContactName AS EvaluatorContactName,
    ev.InputByEmployeeID,
    inputter.EmployeeName AS InputByName,
    ev.WorkScore,
    ev.CommScore,
    ev.EvaluationDate
FROM Evaluation ev
JOIN Employee ee
  ON ee.EmployeeID = ev.EvaluateeEmployeeID
LEFT JOIN Employee evaluator
  ON evaluator.EmployeeID = ev.EvaluatorEmployeeID
LEFT JOIN CustomerContact cc
  ON cc.ContactID = ev.EvaluatorContactID
LEFT JOIN Employee inputter
  ON inputter.EmployeeID = ev.InputByEmployeeID
ORDER BY ev.ProjectID, ev.EvaluationType, ev.EvaluationID;


-- ------------------------------------------------------------
-- F-2. Evaluation average by employee
-- ------------------------------------------------------------
SELECT
    ev.EvaluateeEmployeeID,
    e.EmployeeName,
    ROUND(AVG(ev.WorkScore), 2) AS AvgWorkScore,
    ROUND(AVG(ev.CommScore), 2) AS AvgCommScore,
    COUNT(*) AS EvaluationCount
FROM Evaluation ev
JOIN Employee e
  ON e.EmployeeID = ev.EvaluateeEmployeeID
GROUP BY ev.EvaluateeEmployeeID, e.EmployeeName
ORDER BY ev.EvaluateeEmployeeID;


-- F-3. 평가 진행 상태가 다른 프로젝트 확인
-- 예상: P2026005 고객·PM·동료 모두 있음 / P2026007 PM평가만(고객·동료 평가 전)
--       P2026010은 11/20 종료 후 평가 전이라 행이 없음 → 총 4행
SELECT
    ProjectID,
    EvaluationType,
    COUNT(*) AS EvaluationCount
FROM Evaluation
WHERE ProjectID IN ('P2026005', 'P2026007', 'P2026010')
GROUP BY ProjectID, EvaluationType
ORDER BY ProjectID, EvaluationType;


PROMPT ============================================================
PROMPT [G] 프로젝트·직원 채번 확인
PROMPT ============================================================

-- 예상: 프로젝트 / 2024 / 21, 2025 / 26, 2026 / 18, 2027 / 3
--       직원 2011~2026 16행 (연도별 기존 최대 순번)
SELECT CounterType, CounterYear, LastNo
FROM IdCounter
ORDER BY CounterType, CounterYear;

-- 직원 카운터가 기존 사번보다 뒤에 있어야 새 사번이 겹치지 않음 (예상: 0행)
SELECT
    SUBSTR(e.EmployeeID, 1, 4) AS HireYear,
    MAX(TO_NUMBER(SUBSTR(e.EmployeeID, 5, 4))) AS MaxSeq,
    c.LastNo
FROM Employee e
LEFT JOIN IdCounter c
  ON c.CounterType = '직원'
 AND c.CounterYear = TO_NUMBER(SUBSTR(e.EmployeeID, 1, 4))
GROUP BY SUBSTR(e.EmployeeID, 1, 4), c.LastNo
HAVING c.LastNo IS NULL OR c.LastNo < MAX(TO_NUMBER(SUBSTR(e.EmployeeID, 5, 4)));


PROMPT ============================================================
PROMPT [H] 제약조건 검증
PROMPT 예상 오류 코드와 제약조건 이름이 모두 일치해야 PASS
PROMPT 각 테스트의 변경 사항은 SAVEPOINT로 되돌립니다.
PROMPT ============================================================

DECLARE
    v_failures PLS_INTEGER := 0;
    v_failed_labels VARCHAR2(200);

    PROCEDURE expect_violation (
        p_label      VARCHAR2,
        p_sql        VARCHAR2,
        p_error_code NUMBER,
        p_constraint VARCHAR2
    ) IS
    BEGIN
        SAVEPOINT constraint_test;

        BEGIN
            EXECUTE IMMEDIATE p_sql;

            v_failures := v_failures + 1;
            v_failed_labels := v_failed_labels || p_label || ' ';
            DBMS_OUTPUT.PUT_LINE(
                p_label || ' FAIL: 예상한 제약조건 오류가 발생하지 않았습니다.'
            );
        EXCEPTION
            WHEN OTHERS THEN
                IF SQLCODE = p_error_code
                   AND INSTR(UPPER(SQLERRM), UPPER(p_constraint)) > 0
                THEN
                    DBMS_OUTPUT.PUT_LINE(
                        p_label || ' PASS: ' || p_constraint
                    );
                ELSE
                    v_failures := v_failures + 1;
                    v_failed_labels := v_failed_labels || p_label || ' ';
                    DBMS_OUTPUT.PUT_LINE(
                        p_label || ' FAIL: 예상과 다른 오류 - ' || SQLERRM
                    );
                END IF;
        END;

        ROLLBACK TO constraint_test;
    END;

    PROCEDURE expect_duplicate (
        p_label VARCHAR2,
        p_type  VARCHAR2
    ) IS
    BEGIN
        expect_violation(
            p_label,
            'INSERT INTO Evaluation (
                ProjectID, EvaluationType, EvaluateeEmployeeID,
                EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
                WorkScore, WorkComment, CommScore, CommComment, EvaluationDate
             )
             SELECT
                ProjectID, EvaluationType, EvaluateeEmployeeID,
                EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
                WorkScore, WorkComment, CommScore, CommComment, EvaluationDate
             FROM Evaluation
             WHERE EvaluationType = ''' || p_type || '''
               AND ROWNUM = 1',
            -1,
            'UQ_Evaluation_Source'
        );
    END;

BEGIN
    -- 다른 직원의 이메일로 변경하면 중복 오류가 발생해야 합니다.
    expect_violation(
        'H-1',
        q'[UPDATE Employee
           SET LoginID = 'jeonjonghoon@prampt.co.kr'
           WHERE EmployeeID = '20150005']',
        -1,
        'UQ_Employee_LoginID'
    );

    expect_violation(
        'H-2',
        q'[UPDATE Project
           SET EndDate = DATE '2026-01-01'
           WHERE ProjectID = 'P2026001']',
        -2290,
        'CK_Project_Date'
    );

    -- 컬럼 길이(10자) 안의 잘못된 값을 사용하여 CHECK 제약만 검증합니다.
    expect_violation(
        'H-3',
        q'[UPDATE Assignment
           SET Role = 'INVALID'
           WHERE ProjectID = 'P2026012'
             AND Role = 'PM']',
        -2290,
        'CK_Assignment_Role'
    );

    expect_violation(
        'H-4',
        q'[UPDATE Evaluation
           SET WorkScore = 6
           WHERE EvaluationID = (
               SELECT MIN(EvaluationID) FROM Evaluation
           )]',
        -2290,
        'CK_Eval_WorkScore'
    );

    -- 해당 프로젝트 참여자(입력자 PM)를 사용하여 FK 오류와 구분합니다.
    -- PM 본인이 받은 고객평가는 자기 평가 금지(CK_Eval_NoSelf)에 먼저 걸리므로 제외합니다.
    expect_violation(
        'H-5',
        q'[UPDATE Evaluation
           SET EvaluatorEmployeeID = InputByEmployeeID
           WHERE ProjectID = 'P2026005'
             AND EvaluationType = '고객'
             AND EvaluateeEmployeeID <> InputByEmployeeID
             AND ROWNUM = 1]',
        -2290,
        'CK_Eval_Evaluator'
    );

    -- 추가 인덱스 없이 기존 UNIQUE로 세 유형의 중복을 차단하는지 확인
    expect_duplicate('H-6', '고객');
    expect_duplicate('H-7', 'PM');
    expect_duplicate('H-8', '동료');

    -- 계정은 이메일·비밀번호가 함께 있거나 함께 없어야 함
    expect_violation(
        'H-9',
        q'[UPDATE Employee
           SET Password = NULL
           WHERE EmployeeID = '20150005']',
        -2290,
        'CK_Employee_Account'
    );

    -- 인사 권한은 경영관리 직군만 (20150005는 개발 직군)
    expect_violation(
        'H-10',
        q'[UPDATE Employee
           SET AuthLevel = '인사관리'
           WHERE EmployeeID = '20150005']',
        -2290,
        'CK_Employee_HrRole'
    );

    -- 대소문자·공백만 다른 기술명은 같은 기술 (함수 기반 UNIQUE 인덱스)
    expect_violation(
        'H-11',
        q'[INSERT INTO Skill (SkillName, Category) VALUES ('spring boot', '프레임워크')]',
        -1,
        'UQ_Skill_NormName'
    );

    expect_violation(
        'H-12',
        q'[INSERT INTO Skill (SkillName, Category, Status) VALUES ('새기술', '도구', '보류')]',
        -2290,
        'CK_Skill_Status'
    );

    -- 같은 채번 테이블이라도 프로젝트 순번은 3자리까지 (직원 순번 4자리는 NUMBER(4)가 막음)
    expect_violation(
        'H-13',
        q'[UPDATE IdCounter
           SET LastNo = 1000
           WHERE CounterType = '프로젝트'
             AND CounterYear = 2026]',
        -2290,
        'CK_IdCounter_LastNo'
    );

    -- 가입한 직원(20150005)에게는 초대 코드가 남을 수 없음 (가입할 때 지움)
    expect_violation(
        'H-14',
        q'[UPDATE Employee
           SET InviteCodeHash = 'x', InviteExpiresAt = DATE '2026-12-31'
           WHERE EmployeeID = '20150005']',
        -2290,
        'CK_Employee_Invite'
    );

    IF v_failures > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            '제약조건 검증 실패: ' || v_failures || '건 (' || TRIM(v_failed_labels) || ')'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('제약조건 테스트 14건이 모두 통과했습니다.');
END;
/


PROMPT ============================================================
PROMPT [J] 업무 규칙 데이터 점검 (트리거·애플리케이션이 맡는 규칙)
PROMPT 일반 CHECK로 막을 수 없는 규칙을 시드 데이터가 지키는지 위반 건수로 확인
PROMPT 예상: 15개 모두 Violations = 0 (PASS)
PROMPT ============================================================

COLUMN Rule FORMAT A60

WITH Checks AS (
    SELECT 'J-01 경력 종료일 < 입사일 (DAR-003)' AS Rule, COUNT(*) AS Violations
      FROM Career c JOIN Employee e ON e.EmployeeID = c.EmployeeID
     WHERE c.EndDate >= e.HireDate
    UNION ALL
    SELECT 'J-02 같은 직원 경력 기간 겹침 (DAR-003)', COUNT(*)
      FROM Career a JOIN Career b
        ON a.EmployeeID = b.EmployeeID AND a.CareerID < b.CareerID
       AND a.StartDate <= b.EndDate AND b.StartDate <= a.EndDate
    UNION ALL
    SELECT 'J-03 투입이 프로젝트 실제 기간 밖 (DAR-005)', COUNT(*)
      FROM Assignment a JOIN Project p ON p.ProjectID = a.ProjectID
     WHERE a.AssignStartDate < p.StartDate
        OR a.AssignEndDate > NVL(p.SuspendDate, p.EndDate)
    UNION ALL
    SELECT 'J-04 입사 전 투입 (DAR-005)', COUNT(*)
      FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
     WHERE a.AssignStartDate < e.HireDate
    UNION ALL
    SELECT 'J-05 같은 직원·프로젝트·직무 기간 겹침 (DAR-006)', COUNT(*)
      FROM Assignment a JOIN Assignment b
        ON a.EmployeeID = b.EmployeeID AND a.ProjectID = b.ProjectID AND a.Role = b.Role
       AND a.AssignmentID < b.AssignmentID
       AND a.AssignStartDate <= b.AssignEndDate AND b.AssignStartDate <= a.AssignEndDate
    UNION ALL
    SELECT 'J-06 PM이 2명 이상인 프로젝트 (DAR-007)', COUNT(*)
      FROM (SELECT ProjectID FROM Assignment WHERE Role = 'PM'
             GROUP BY ProjectID HAVING COUNT(DISTINCT EmployeeID) > 1)
    UNION ALL
    SELECT 'J-07 개발 직군이 아닌 직원의 투입 (DAR-008)', COUNT(*)
      FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
     WHERE e.JobGroup <> '개발'
    UNION ALL
    SELECT 'J-08 퇴직자의 끝나지 않은 투입 (AS-32)', COUNT(*)
      FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
     WHERE e.EmploymentStatus = '퇴직' AND a.AssignEndDate > DATE '2026-11-25'
    UNION ALL
    SELECT 'J-09 투입이 없는 참여 (DAR-020)', COUNT(*)
      FROM Participation pa
     WHERE NOT EXISTS (SELECT 1 FROM Assignment a
                        WHERE a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID)
    UNION ALL
    SELECT 'J-10 평가일 <= 실제 종료일 (DAR-014)', COUNT(*)
      FROM Evaluation ev JOIN Project p ON p.ProjectID = ev.ProjectID
     WHERE ev.EvaluationDate <= NVL(p.SuspendDate, p.EndDate)
    UNION ALL
    SELECT 'J-11 PM평가 평가자·고객평가 입력자가 PM 아님 (DAR-011)', COUNT(*)
      FROM Evaluation ev
     WHERE NOT EXISTS (SELECT 1 FROM Assignment a
                        WHERE a.ProjectID = ev.ProjectID AND a.Role = 'PM'
                          AND a.EmployeeID = CASE ev.EvaluationType
                                                 WHEN 'PM' THEN ev.EvaluatorEmployeeID
                                                 WHEN '고객' THEN ev.InputByEmployeeID END)
       AND ev.EvaluationType IN ('PM', '고객')
    UNION ALL
    SELECT 'J-12 동료평가 평가자가 PM (DAR-011)', COUNT(*)
      FROM Evaluation ev
     WHERE ev.EvaluationType = '동료'
       AND EXISTS (SELECT 1 FROM Assignment a
                    WHERE a.ProjectID = ev.ProjectID AND a.Role = 'PM'
                      AND a.EmployeeID = ev.EvaluatorEmployeeID)
    UNION ALL
    SELECT 'J-13 고객평가 담당자가 발주처 소속 아님 (DAR-009)', COUNT(*)
      FROM Evaluation ev
      JOIN Project p ON p.ProjectID = ev.ProjectID
      JOIN CustomerContact cc ON cc.ContactID = ev.EvaluatorContactID
     WHERE cc.CustomerID <> p.CustomerID
    UNION ALL
    SELECT 'J-14 직원번호 앞 4자리 <> 입사연도 (AS-16)', COUNT(*)
      FROM Employee
     WHERE SUBSTR(EmployeeID, 1, 4) <> TO_CHAR(HireDate, 'YYYY') OR SUBSTR(EmployeeID, 5) = '0000'
    UNION ALL
    SELECT 'J-15 채번 마지막 번호 < 실제 최대 번호 (AS-17)', COUNT(*)
      FROM (SELECT SUBSTR(ProjectID, 2, 4) AS Yr, MAX(TO_NUMBER(SUBSTR(ProjectID, 6))) AS MaxNo
              FROM Project GROUP BY SUBSTR(ProjectID, 2, 4)) m
      LEFT JOIN IdCounter ic
        ON ic.CounterType = '프로젝트' AND ic.CounterYear = TO_NUMBER(m.Yr)
     WHERE ic.LastNo IS NULL OR ic.LastNo < m.MaxNo
)
SELECT Rule, Violations, CASE WHEN Violations = 0 THEN 'PASS' ELSE 'FAIL' END AS CheckResult
  FROM Checks;


PROMPT ============================================================
PROMPT [I] IMPORTANT NOTE ABOUT BUSINESS RULES
PROMPT ============================================================

PROMPT The following ERD v1.1 rules are NOT normal CHECK constraints
PROMPT in 01_create_tables.sql and therefore are NOT automatically
PROMPT proven by the tests above:
PROMPT
PROMPT - Career.EndDate must be before Employee.HireDate
PROMPT - Career periods for one employee must not overlap
PROMPT - Assignment must stay within the project actual period
PROMPT - Assignment start must be after Employee.HireDate
PROMPT - Same Employee + Project + Role periods must not overlap
PROMPT - One project may have at most one PM
PROMPT - Assignment target must be active developer
PROMPT - Evaluation business-role checks (PM / peer / customer)
PROMPT - EvaluationDate must be after actual project end
PROMPT - Project dates cannot change after an evaluation exists
PROMPT
PROMPT The seed data itself is checked against these rules in [J] above.
PROMPT New writes are validated by the application (ProjectRuleService etc.).


PROMPT ============================================================
PROMPT 03_verify.sql completed.
PROMPT ============================================================
