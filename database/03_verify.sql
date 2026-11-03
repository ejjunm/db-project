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
           30 AS ExpectedCount, COUNT(*) AS ActualCount
    FROM Employee
    UNION ALL
    SELECT 'Skill', 15, COUNT(*) FROM Skill
    UNION ALL
    SELECT 'IdCounter', 3, COUNT(*) FROM IdCounter
    UNION ALL
    SELECT 'Customer', 5, COUNT(*) FROM Customer
    UNION ALL
    SELECT 'Career', 3, COUNT(*) FROM Career
    UNION ALL
    SELECT 'EmployeeSkill', 82, COUNT(*) FROM EmployeeSkill
    UNION ALL
    SELECT 'CustomerContact', 5, COUNT(*) FROM CustomerContact
    UNION ALL
    SELECT 'Project', 12, COUNT(*) FROM Project
    UNION ALL
    SELECT 'Participation', 46, COUNT(*) FROM Participation
    UNION ALL
    SELECT 'Assignment', 47, COUNT(*) FROM Assignment
    UNION ALL
    SELECT 'Evaluation', 7, COUNT(*) FROM Evaluation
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
-- ------------------------------------------------------------
SELECT
    EmploymentStatus,
    COUNT(*) AS EmployeeCount
FROM Employee
GROUP BY EmploymentStatus
ORDER BY EmploymentStatus;


-- ------------------------------------------------------------
-- C-3. Management accounts
-- ------------------------------------------------------------
SELECT
    EmployeeID,
    EmployeeName,
    JobGroup,
    AuthLevel
FROM Employee
WHERE AuthLevel = '경영진'
ORDER BY EmployeeID;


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
-- Demo date: 2026-11-05
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    c.CustomerName,
    p.StartDate,
    p.EndDate,
    p.SuspendDate,
    CASE
        WHEN DATE '2026-11-05' < p.StartDate
            THEN '예정'
        WHEN DATE '2026-11-05' <= NVL(p.SuspendDate, p.EndDate)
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
-- 예상 결과: P2026001, P2026004, P2026005, P2026006, P2026007
-- ------------------------------------------------------------
SELECT
    ProjectID,
    ProjectName,
    StartDate,
    EndDate,
    SuspendDate
FROM Project
WHERE StartDate <= DATE '2026-11-05'
  AND DATE '2026-11-05' <= NVL(SuspendDate, EndDate)
ORDER BY ProjectID;

-- ------------------------------------------------------------
-- D-4. 중간발표 및 최종발표 시점의 프로젝트 상태 비교
-- 날짜별 예상: 수행 중 5건, 종료 4건, 중단 1건, 예정 2건
-- ------------------------------------------------------------
WITH DemoDates AS (
    SELECT DATE '2026-11-05' AS DemoDate FROM dual
    UNION ALL
    SELECT DATE '2026-12-10' FROM dual
),
ExpectedStates AS (
    SELECT '수행 중' AS ProjectStatus, 5 AS ExpectedCount FROM dual
    UNION ALL
    SELECT '종료', 4 FROM dual
    UNION ALL
    SELECT '중단', 1 FROM dual
    UNION ALL
    SELECT '예정', 2 FROM dual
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
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    COUNT(DISTINCT a.EmployeeID) AS CurrentEmployeeCount
FROM Project p
JOIN Assignment a
  ON a.ProjectID = p.ProjectID
WHERE DATE '2026-11-05'
      BETWEEN a.AssignStartDate AND a.AssignEndDate
GROUP BY p.ProjectID, p.ProjectName
ORDER BY p.ProjectID;


-- ------------------------------------------------------------
-- E-3. Current employees and roles for active project P2026001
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
WHERE a.ProjectID = 'P2026001'
  AND DATE '2026-11-05'
      BETWEEN a.AssignStartDate AND a.AssignEndDate
ORDER BY a.Role, e.EmployeeID;


-- ------------------------------------------------------------
-- E-4. Employee project history
-- Example employee: 20250001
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
WHERE a.EmployeeID = '20250001'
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


-- F-3. 두 종료 프로젝트의 평가 유형 확인
-- 예상: 프로젝트별 고객 / PM / 동료, 총 6행
SELECT
    ProjectID,
    EvaluationType,
    COUNT(*) AS EvaluationCount
FROM Evaluation
WHERE ProjectID IN ('P2026002', 'P2026008')
GROUP BY ProjectID, EvaluationType
ORDER BY ProjectID, EvaluationType;


PROMPT ============================================================
PROMPT [G] 프로젝트 채번 확인
PROMPT ============================================================

-- 예상: 프로젝트 / 2025 / 1, 2026 / 9, 2027 / 2
SELECT CounterType, CounterYear, LastNo
FROM IdCounter
ORDER BY CounterType, CounterYear;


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
           SET LoginID = 'kimminjun@prampt.co.kr'
           WHERE EmployeeID = '20240002']',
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
           WHERE ProjectID = 'P2026001'
             AND EmployeeID = '20250001'
             AND Role = '프로그래머']',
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

    -- 해당 프로젝트 참여자를 사용하여 FK 오류와 구분합니다.
    expect_violation(
        'H-5',
        q'[UPDATE Evaluation
           SET EvaluatorEmployeeID = '20240002'
           WHERE ProjectID = 'P2026002'
             AND EvaluationType = '고객'
             AND ROWNUM = 1]',
        -2290,
        'CK_Eval_Evaluator'
    );

    -- 추가 인덱스 없이 기존 UNIQUE로 세 유형의 중복을 차단하는지 확인
    expect_duplicate('H-6', '고객');
    expect_duplicate('H-7', 'PM');
    expect_duplicate('H-8', '동료');

    IF v_failures > 0 THEN
        RAISE_APPLICATION_ERROR(
            -20001,
            '제약조건 검증 실패: ' || v_failures || '건 (' || TRIM(v_failed_labels) || ')'
        );
    END IF;

    DBMS_OUTPUT.PUT_LINE('제약조건 테스트 8건이 모두 통과했습니다.');
END;
/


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
PROMPT These rules must be verified later after Trigger/Application
PROMPT validation is implemented by the responsible team members.


PROMPT ============================================================
PROMPT 03_verify.sql completed.
PROMPT ============================================================
