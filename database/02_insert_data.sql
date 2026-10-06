-- ============================================================
-- MJU Database Project
-- File: 02_insert_data.sql
-- DBMS: Oracle 12c+
-- Purpose: Insert initial/test data
--
-- IMPORTANT:
-- Password / RRN_Encrypted / RRN_Hash values below are TEST SEED
-- values only so that the SQL can run now.
-- Replace them later with real bcrypt/AES/HMAC values from member A.
-- ============================================================

SET DEFINE OFF;

-- ============================================================
-- 1. IdCounter
-- ============================================================

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('EMP', 2024, 2);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('EMP', 2025, 2);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('EMP', 2026, 4);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('PRJ', 2025, 1);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('PRJ', 2026, 4);


-- ============================================================
-- 2. Employee
-- ============================================================

-- 20240001: active developer / management / PM candidate
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20240001', 'kimminjun', 'TEST_BCRYPT_20240001', '김민준',
    'TEST_AES_20240001', 'TEST_HMAC_20240001',
    '학사', DATE '2024-01-15', '개발',
    '경영진', '고급', '재직'
);

-- 20240002: active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20240002', 'parksoyeon', 'TEST_BCRYPT_20240002', '박소연',
    'TEST_AES_20240002', 'TEST_HMAC_20240002',
    '석사', DATE '2024-03-04', '개발',
    '일반직원', '고급', '재직'
);

-- 20250001: active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20250001', 'leejisoo', 'TEST_BCRYPT_20250001', '이지수',
    'TEST_AES_20250001', 'TEST_HMAC_20250001',
    '학사', DATE '2025-02-10', '개발',
    '일반직원', '중급', '재직'
);

-- 20250002: management employee
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20250002', 'choijunho', 'TEST_BCRYPT_20250002', '최준호',
    'TEST_AES_20250002', 'TEST_HMAC_20250002',
    '학사', DATE '2025-01-02', '경영관리',
    '경영진', NULL, '재직'
);

-- 20260001: junior active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260001', 'jungyuna', 'TEST_BCRYPT_20260001', '정유나',
    'TEST_AES_20260001', 'TEST_HMAC_20260001',
    '전문학사', DATE '2026-01-05', '개발',
    '일반직원', '초급', '재직'
);

-- 20260002: retired developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260002', 'kanghyunwoo', 'TEST_BCRYPT_20260002', '강현우',
    'TEST_AES_20260002', 'TEST_HMAC_20260002',
    '학사', DATE '2026-02-01', '개발',
    '일반직원', '중급', '퇴직'
);

-- 20260003: marketing employee (not assignable as developer)
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260003', 'hanseojun', 'TEST_BCRYPT_20260003', '한서준',
    'TEST_AES_20260003', 'TEST_HMAC_20260003',
    '학사', DATE '2026-03-02', '마케팅',
    '일반직원', NULL, '재직'
);

-- 20260004: R&D employee
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260004', 'limjiwoo', 'TEST_BCRYPT_20260004', '임지우',
    'TEST_AES_20260004', 'TEST_HMAC_20260004',
    '박사', DATE '2026-04-01', '연구개발',
    '일반직원', '고급', '재직'
);


-- ============================================================
-- 3. Skill
-- ============================================================

INSERT INTO Skill (SkillName, Category) VALUES ('Java',       '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Python',     '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('JavaScript', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Spring',     '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('React',      '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Oracle',     'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('PostgreSQL', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('Git',        '도구');


-- ============================================================
-- 4. Customer
-- ============================================================

INSERT INTO Customer (CustomerName)
VALUES ('한빛금융');

INSERT INTO Customer (CustomerName)
VALUES ('새롬물류');

INSERT INTO Customer (CustomerName)
VALUES ('미래공공기관');


-- ============================================================
-- 5. Career
-- External career only; every EndDate is before Employee.HireDate
-- ============================================================

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20240001', 'ABC테크',
    DATE '2020-01-02', DATE '2023-12-29',
    '백엔드 개발자', 'Java/Spring 기반 업무 시스템 개발'
);

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20240002', '데이터랩',
    DATE '2021-03-01', DATE '2024-02-20',
    '데이터 엔지니어', '데이터 처리 및 Oracle 기반 프로젝트 수행'
);

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20250001', '웹솔루션',
    DATE '2023-01-02', DATE '2024-12-31',
    '웹 개발자', 'React 및 Java 기반 웹 서비스 개발'
);


-- ============================================================
-- 6. EmployeeSkill
-- SkillID is looked up by SkillName so identity values are not hard-coded.
-- ============================================================

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Java';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Spring';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Oracle';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Git';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'Python';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'Oracle';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'Java';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'React';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'JavaScript';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20260001', SkillID FROM Skill WHERE SkillName = 'React';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20260001', SkillID FROM Skill WHERE SkillName = 'Git';


-- ============================================================
-- 7. CustomerContact
-- ============================================================

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '김영희', '02-1000-1001 / younghee@hanbit.test'
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '오세훈', '02-2000-2001 / sehun@saerom.test'
FROM Customer
WHERE CustomerName = '새롬물류';

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '박은지', '02-3000-3001 / eunji@mirae.test'
FROM Customer
WHERE CustomerName = '미래공공기관';


-- ============================================================
-- 8. Project
--
-- P2025001 : past/legacy project
-- P2026001 : active project (as of 2026-10-06)
-- P2026002 : completed project
-- P2026003 : suspended project
-- P2026004 : planned project
-- ============================================================

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2025001', '금융 업무 고도화 프로젝트', CustomerID,
    DATE '2025-09-01', DATE '2025-12-20', NULL
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026001', '물류 통합 관리 시스템', CustomerID,
    DATE '2026-07-01', DATE '2026-12-31', NULL
FROM Customer
WHERE CustomerName = '새롬물류';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026002', '금융 고객 포털 구축', CustomerID,
    DATE '2026-02-01', DATE '2026-06-30', NULL
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026003', '공공 데이터 플랫폼 구축', CustomerID,
    DATE '2026-03-01', DATE '2026-12-31', DATE '2026-05-15'
FROM Customer
WHERE CustomerName = '미래공공기관';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026004', '차세대 물류 모바일 시스템', CustomerID,
    DATE '2026-11-01', DATE '2027-03-31', NULL
FROM Customer
WHERE CustomerName = '새롬물류';


-- ============================================================
-- 9. Participation
-- ============================================================

-- Past project P2025001
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2025001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2025001');

-- Active project P2026001
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260001', 'P2026001');

-- Completed project P2026002
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260001', 'P2026002');

-- Suspended project P2026003
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026003');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026003');


-- ============================================================
-- 10. Assignment
-- ============================================================

-- P2025001
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2025001', 'PM',
    DATE '2025-09-01', DATE '2025-12-20'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2025001', '프로그래머',
    DATE '2025-09-01', DATE '2025-12-20'
);

-- P2026001 - active
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2026001', 'PM',
    DATE '2026-07-01', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026001', 'PL',
    DATE '2026-07-01', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026001', '프로그래머',
    DATE '2026-07-15', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20260001', 'P2026001', '테스터',
    DATE '2026-08-01', DATE '2026-12-31'
);

-- P2026002 - completed
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2026002', 'PM',
    DATE '2026-02-01', DATE '2026-06-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026002', '분석가',
    DATE '2026-02-01', DATE '2026-04-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026002', '프로그래머',
    DATE '2026-02-10', DATE '2026-06-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20260001', 'P2026002', '테스터',
    DATE '2026-03-01', DATE '2026-06-30'
);

-- P2026003 - suspended
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026003', 'PM',
    DATE '2026-03-01', DATE '2026-05-15'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026003', '프로그래머',
    DATE '2026-03-10', DATE '2026-05-15'
);


-- ============================================================
-- 11. Evaluation
-- Use completed project P2026002
-- ============================================================

-- Customer evaluation: customer contact evaluates employee;
-- PM 20240001 enters the evaluation on behalf of the customer.
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
SELECT
    'P2026002',
    '고객',
    '20250001',
    NULL,
    cc.ContactID,
    '20240001',
    5,
    '업무 이해도가 높고 결과물의 품질이 우수함',
    4,
    '고객 요청에 대한 응답과 협업이 원활함',
    DATE '2026-07-10'
FROM CustomerContact cc
JOIN Customer c
  ON c.CustomerID = cc.CustomerID
WHERE c.CustomerName = '한빛금융'
  AND cc.ContactName = '김영희';

-- PM evaluation
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    'PM',
    '20250001',
    '20240001',
    NULL,
    NULL,
    4,
    '담당 개발 업무를 일정에 맞추어 안정적으로 수행함',
    4,
    '팀 내 의사소통이 원활하고 협업 태도가 좋음',
    DATE '2026-07-11'
);

-- Peer evaluation
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    '동료',
    '20250001',
    '20240002',
    NULL,
    NULL,
    4,
    '개발 과정에서 맡은 업무를 성실하게 수행함',
    5,
    '문제 발생 시 적극적으로 공유하고 협력함',
    DATE '2026-07-12'
);

-- Additional PM evaluation for tester
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    'PM',
    '20260001',
    '20240001',
    NULL,
    NULL,
    4,
    '테스트 케이스 작성과 결함 확인을 충실히 수행함',
    4,
    '개발자와의 결함 공유가 원활함',
    DATE '2026-07-11'
);


COMMIT;

PROMPT ============================================================
PROMPT 02_insert_data.sql completed successfully.
PROMPT ============================================================
