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

SET SERVEROUTPUT ON;
SET DEFINE OFF;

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

SELECT 'Employee' AS TableName, COUNT(*) AS RowCount FROM Employee
UNION ALL
SELECT 'Skill', COUNT(*) FROM Skill
UNION ALL
SELECT 'IdCounter', COUNT(*) FROM IdCounter
UNION ALL
SELECT 'Customer', COUNT(*) FROM Customer
UNION ALL
SELECT 'Career', COUNT(*) FROM Career
UNION ALL
SELECT 'EmployeeSkill', COUNT(*) FROM EmployeeSkill
UNION ALL
SELECT 'CustomerContact', COUNT(*) FROM CustomerContact
UNION ALL
SELECT 'Project', COUNT(*) FROM Project
UNION ALL
SELECT 'Participation', COUNT(*) FROM Participation
UNION ALL
SELECT 'Assignment', COUNT(*) FROM Assignment
UNION ALL
SELECT 'Evaluation', COUNT(*) FROM Evaluation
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
-- Demo date: 2026-10-06
-- ------------------------------------------------------------
SELECT
    p.ProjectID,
    p.ProjectName,
    c.CustomerName,
    p.StartDate,
    p.EndDate,
    p.SuspendDate,
    CASE
        WHEN DATE '2026-10-06' < p.StartDate
            THEN '예정'
        WHEN DATE '2026-10-06' <= NVL(p.SuspendDate, p.EndDate)
            THEN '수행중'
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
-- Expected: P2026001
-- ------------------------------------------------------------
SELECT
    ProjectID,
    ProjectName,
    StartDate,
    EndDate,
    SuspendDate
FROM Project
WHERE StartDate <= DATE '2026-10-06'
  AND DATE '2026-10-06' <= NVL(SuspendDate, EndDate)
ORDER BY ProjectID;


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
WHERE DATE '2026-10-06'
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
  AND DATE '2026-10-06'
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


-- ------------------------------------------------------------
-- F-3. Evaluation types available in completed project P2026002
-- ------------------------------------------------------------
SELECT
    EvaluationType,
    COUNT(*) AS EvaluationCount
FROM Evaluation
WHERE ProjectID = 'P2026002'
GROUP BY EvaluationType
ORDER BY EvaluationType;


PROMPT ============================================================
PROMPT [G] ID COUNTER CHECK
PROMPT ============================================================

SELECT
    CounterType,
    CounterYear,
    LastNo
FROM IdCounter
ORDER BY CounterType, CounterYear;


PROMPT ============================================================
PROMPT [H] SAFE DECLARATIVE CONSTRAINT TESTS
PROMPT Expected result: every test prints PASSED.
PROMPT These tests roll back their own changes.
PROMPT ============================================================


-- ------------------------------------------------------------
-- H-1. Duplicate LoginID must fail
-- ------------------------------------------------------------
DECLARE
    v_dummy NUMBER;
BEGIN
    SAVEPOINT test_duplicate_login;

    BEGIN
        INSERT INTO Employee (
            EmployeeID, LoginID, Password, EmployeeName,
            RRN_Encrypted, RRN_Hash,
            FinalEducation, HireDate, JobGroup,
            AuthLevel, TechGrade, EmploymentStatus
        )
        VALUES (
            '20990001', 'kimminjun', 'TEST',
            '중복테스트', 'TEST_AES_DUP', 'TEST_HMAC_DUP',
            '학사', DATE '2099-01-01', '개발',
            '일반직원', '초급', '재직'
        );

        DBMS_OUTPUT.PUT_LINE(
            'H-1 FAILED: duplicate LoginID was accepted.'
        );

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            DBMS_OUTPUT.PUT_LINE(
                'H-1 PASSED: duplicate LoginID was rejected.'
            );
    END;

    ROLLBACK TO test_duplicate_login;
END;
/


-- ------------------------------------------------------------
-- H-2. Invalid project date must fail
-- ------------------------------------------------------------
DECLARE
BEGIN
    SAVEPOINT test_project_date;

    BEGIN
        UPDATE Project
        SET EndDate = DATE '2026-01-01'
        WHERE ProjectID = 'P2026001';

        DBMS_OUTPUT.PUT_LINE(
            'H-2 FAILED: invalid project date was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'H-2 PASSED: invalid project date was rejected. '
                || SQLERRM
            );
    END;

    ROLLBACK TO test_project_date;
END;
/


-- ------------------------------------------------------------
-- H-3. Invalid assignment role must fail
-- ------------------------------------------------------------
DECLARE
BEGIN
    SAVEPOINT test_assignment_role;

    BEGIN
        INSERT INTO Assignment (
            EmployeeID,
            ProjectID,
            Role,
            AssignStartDate,
            AssignEndDate
        )
        VALUES (
            '20240001',
            'P2026001',
            'INVALID_ROLE',
            DATE '2026-09-01',
            DATE '2026-09-30'
        );

        DBMS_OUTPUT.PUT_LINE(
            'H-3 FAILED: invalid Assignment.Role was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'H-3 PASSED: invalid Assignment.Role was rejected. '
                || SQLERRM
            );
    END;

    ROLLBACK TO test_assignment_role;
END;
/


-- ------------------------------------------------------------
-- H-4. Evaluation score outside 1~5 must fail
-- ------------------------------------------------------------
DECLARE
BEGIN
    SAVEPOINT test_eval_score;

    BEGIN
        UPDATE Evaluation
        SET WorkScore = 6
        WHERE EvaluationID = (
            SELECT MIN(EvaluationID)
            FROM Evaluation
        );

        DBMS_OUTPUT.PUT_LINE(
            'H-4 FAILED: WorkScore = 6 was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'H-4 PASSED: WorkScore = 6 was rejected. '
                || SQLERRM
            );
    END;

    ROLLBACK TO test_eval_score;
END;
/


-- ------------------------------------------------------------
-- H-5. Customer evaluation must not use employee evaluator
-- ------------------------------------------------------------
DECLARE
BEGIN
    SAVEPOINT test_eval_type_rule;

    BEGIN
        UPDATE Evaluation
        SET EvaluatorEmployeeID = '20240002'
        WHERE EvaluationType = '고객'
          AND ROWNUM = 1;

        DBMS_OUTPUT.PUT_LINE(
            'H-5 FAILED: invalid customer evaluator was accepted.'
        );

    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE(
                'H-5 PASSED: invalid customer evaluator was rejected. '
                || SQLERRM
            );
    END;

    ROLLBACK TO test_eval_type_rule;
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
