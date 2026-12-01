-- ============================================================
-- MJU Database Project
-- File: 01_create_tables.sql
-- DBMS: Oracle 12c+
-- Purpose: Create tables, declarative constraints and indexes
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET DEFINE OFF
SET SQLBLANKLINES ON
PROMPT [1/11] Creating Employee...

CREATE TABLE Employee (
    EmployeeID         VARCHAR2(8 CHAR)     NOT NULL,
    LoginID            VARCHAR2(100 CHAR),
    Password           VARCHAR2(255 CHAR),
    EmployeeName       VARCHAR2(50 CHAR)    NOT NULL,
    RRN_Encrypted      VARCHAR2(255 CHAR)   NOT NULL,
    RRN_Hash           VARCHAR2(255 CHAR)   NOT NULL,
    FinalEducation     VARCHAR2(10 CHAR)    NOT NULL,
    HireDate           DATE                 NOT NULL,
    JobGroup           VARCHAR2(10 CHAR)    NOT NULL,
    AuthLevel          VARCHAR2(10 CHAR)    DEFAULT '일반직원' NOT NULL,
    TechGrade          VARCHAR2(10 CHAR),
    EmploymentStatus   VARCHAR2(10 CHAR)    DEFAULT '재직' NOT NULL,
    CreatedAt          DATE                 DEFAULT SYSDATE NOT NULL,
    UpdatedAt          DATE                 DEFAULT SYSDATE NOT NULL,
    -- 회원가입용 1회용 초대 코드 (인사가 등록·재발급할 때 만듦). 원문은 저장하지 않고 SHA-256만, 가입하면 지움
    InviteCodeHash     VARCHAR2(64 CHAR),
    InviteExpiresAt    DATE,

    CONSTRAINT PK_Employee PRIMARY KEY (EmployeeID),
    CONSTRAINT UQ_Employee_LoginID UNIQUE (LoginID),
    CONSTRAINT UQ_Employee_RRNHash UNIQUE (RRN_Hash),

    CONSTRAINT CK_Employee_ID
        CHECK (REGEXP_LIKE(EmployeeID, '^[0-9]{8}$')),

    CONSTRAINT CK_Employee_LoginID
        CHECK (LoginID = LOWER(LoginID) AND INSTR(LoginID, '@') > 1),

    -- 인사가 사번을 발급한 직후에는 계정이 없음 (둘 다 NULL). 회원가입하면 둘 다 채워짐
    CONSTRAINT CK_Employee_Account
        CHECK ((LoginID IS NULL AND Password IS NULL)
            OR (LoginID IS NOT NULL AND Password IS NOT NULL)),

    -- 초대 코드와 만료일은 함께 있고, 가입한 직원(계정 있음)에게는 남아 있지 않음
    CONSTRAINT CK_Employee_Invite
        CHECK ((InviteCodeHash IS NULL AND InviteExpiresAt IS NULL)
            OR (InviteCodeHash IS NOT NULL AND InviteExpiresAt IS NOT NULL AND LoginID IS NULL)),

    CONSTRAINT CK_Employee_FinalEducation
        CHECK (FinalEducation IN ('고졸 이하', '전문학사', '학사', '석사', '박사')),

    CONSTRAINT CK_Employee_JobGroup
        CHECK (JobGroup IN ('개발', '마케팅', '경영관리', '연구개발')),

    CONSTRAINT CK_Employee_AuthLevel
        CHECK (AuthLevel IN ('일반직원', '인사관리', '경영진')),

    -- 인사 권한은 경영관리 직군에게만 부여
    CONSTRAINT CK_Employee_HrRole
        CHECK (AuthLevel <> '인사관리' OR JobGroup = '경영관리'),

    CONSTRAINT CK_Employee_TechGrade
        CHECK (TechGrade IS NULL OR TechGrade IN ('초급', '중급', '고급', '특급')),

    CONSTRAINT CK_Employee_Employment
        CHECK (EmploymentStatus IN ('재직', '퇴직'))
);

PROMPT [2/11] Creating Skill...

CREATE TABLE Skill (
    SkillID       NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    SkillName     VARCHAR2(50 CHAR) NOT NULL,
    Category      VARCHAR2(10 CHAR) NOT NULL,
    Status        VARCHAR2(10 CHAR) DEFAULT '승인' NOT NULL,
    RequestedBy   VARCHAR2(8 CHAR),
    CreatedAt     DATE              DEFAULT SYSDATE NOT NULL,

    CONSTRAINT PK_Skill PRIMARY KEY (SkillID),

    -- 직원이 요청한 기술 (인사가 직접 등록한 기술은 NULL)
    CONSTRAINT FK_Skill_RequestedBy
        FOREIGN KEY (RequestedBy)
        REFERENCES Employee (EmployeeID),

    CONSTRAINT CK_Skill_Category
        CHECK (Category IN ('언어', '프레임워크', 'DBMS', '도구',
                            '디자인·편집', '마케팅', '연구·분석', '경영지원', '기타')),

    -- 검토중 = 요청한 직원 본인 프로필에만 보이고, 인사가 승인하면 공용 목록에 공개
    CONSTRAINT CK_Skill_Status
        CHECK (Status IN ('승인', '검토중'))
);

-- 기술명 중복은 대소문자·공백을 무시하고 막음 ('Spring Boot' = 'springboot').
-- 같은 이름은 당연히 같은 정규화 값이므로 SkillName UNIQUE 제약을 따로 두지 않음
CREATE UNIQUE INDEX UQ_Skill_NormName
    ON Skill (UPPER(REPLACE(SkillName, ' ', '')));

PROMPT [3/11] Creating IdCounter...

CREATE TABLE IdCounter (
    CounterType   VARCHAR2(10 CHAR) NOT NULL,
    CounterYear   NUMBER(4)         NOT NULL,
    LastNo        NUMBER(4)         DEFAULT 0 NOT NULL,

    CONSTRAINT PK_IdCounter PRIMARY KEY (CounterType, CounterYear),
    CONSTRAINT CK_IdCounter_Type CHECK (CounterType IN ('프로젝트', '직원')),
    -- 프로젝트번호 순번 3자리 (P2026001), 직원번호 순번 4자리 (20260001)
    CONSTRAINT CK_IdCounter_LastNo
        CHECK ((CounterType = '프로젝트' AND LastNo BETWEEN 0 AND 999)
            OR (CounterType = '직원' AND LastNo BETWEEN 0 AND 9999))
);

PROMPT [4/11] Creating Customer...

CREATE TABLE Customer (
    CustomerID      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    CustomerName    VARCHAR2(100 CHAR) NOT NULL,

    CONSTRAINT PK_Customer PRIMARY KEY (CustomerID),
    CONSTRAINT UQ_Customer_Name UNIQUE (CustomerName)
);

PROMPT [5/11] Creating Career...

CREATE TABLE Career (
    CareerID          NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    EmployeeID        VARCHAR2(8 CHAR)    NOT NULL,
    CompanyName       VARCHAR2(100 CHAR)  NOT NULL,
    StartDate         DATE                NOT NULL,
    EndDate           DATE                NOT NULL,
    RoleDescription   VARCHAR2(100 CHAR),
    WorkDescription   VARCHAR2(1000 CHAR),

    CONSTRAINT PK_Career PRIMARY KEY (CareerID),

    CONSTRAINT FK_Career_Employee
        FOREIGN KEY (EmployeeID)
        REFERENCES Employee (EmployeeID),

    CONSTRAINT CK_Career_Date
        CHECK (StartDate <= EndDate)
);

PROMPT [6/11] Creating EmployeeSkill...

CREATE TABLE EmployeeSkill (
    EmployeeID    VARCHAR2(8 CHAR) NOT NULL,
    SkillID       NUMBER(10)       NOT NULL,

    CONSTRAINT PK_EmployeeSkill PRIMARY KEY (EmployeeID, SkillID),

    CONSTRAINT FK_EmpSkill_Employee
        FOREIGN KEY (EmployeeID)
        REFERENCES Employee (EmployeeID),

    CONSTRAINT FK_EmpSkill_Skill
        FOREIGN KEY (SkillID)
        REFERENCES Skill (SkillID)
);

PROMPT [7/11] Creating CustomerContact...

CREATE TABLE CustomerContact (
    ContactID      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    CustomerID     NUMBER(10)         NOT NULL,
    ContactName    VARCHAR2(50 CHAR)  NOT NULL,
    ContactInfo    VARCHAR2(100 CHAR),

    CONSTRAINT PK_CustomerContact PRIMARY KEY (ContactID),

    CONSTRAINT FK_Contact_Customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID)
);

PROMPT [8/11] Creating Project...

CREATE TABLE Project (
    ProjectID       VARCHAR2(8 CHAR)    NOT NULL,
    ProjectName     VARCHAR2(100 CHAR)  NOT NULL,
    CustomerID      NUMBER(10)          NOT NULL,
    StartDate       DATE                NOT NULL,
    EndDate         DATE                NOT NULL,
    SuspendDate     DATE,

    CONSTRAINT PK_Project PRIMARY KEY (ProjectID),

    CONSTRAINT FK_Project_Customer
        FOREIGN KEY (CustomerID)
        REFERENCES Customer (CustomerID),

    CONSTRAINT CK_Project_ID
        CHECK (REGEXP_LIKE(ProjectID, '^P[0-9]{7}$')),

    CONSTRAINT CK_Project_Date
        CHECK (StartDate <= EndDate),

    CONSTRAINT CK_Project_SuspendDate
        CHECK (
            SuspendDate IS NULL
            OR (StartDate <= SuspendDate AND SuspendDate <= EndDate)
        )
);

PROMPT [9/11] Creating Participation...

CREATE TABLE Participation (
    EmployeeID    VARCHAR2(8 CHAR) NOT NULL,
    ProjectID     VARCHAR2(8 CHAR) NOT NULL,

    CONSTRAINT PK_Participation PRIMARY KEY (EmployeeID, ProjectID),

    CONSTRAINT FK_Participation_Employee
        FOREIGN KEY (EmployeeID)
        REFERENCES Employee (EmployeeID),

    CONSTRAINT FK_Participation_Project
        FOREIGN KEY (ProjectID)
        REFERENCES Project (ProjectID)
);

PROMPT [10/11] Creating Assignment...

CREATE TABLE Assignment (
    AssignmentID      NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    EmployeeID        VARCHAR2(8 CHAR)   NOT NULL,
    ProjectID         VARCHAR2(8 CHAR)   NOT NULL,
    Role              VARCHAR2(10 CHAR)  NOT NULL,
    AssignStartDate   DATE               NOT NULL,
    AssignEndDate     DATE               NOT NULL,

    CONSTRAINT PK_Assignment PRIMARY KEY (AssignmentID),

    CONSTRAINT FK_Assignment_Participation
        FOREIGN KEY (EmployeeID, ProjectID)
        REFERENCES Participation (EmployeeID, ProjectID),

    CONSTRAINT CK_Assignment_Role
        CHECK (Role IN ('PM', 'PL', '분석가', '설계자', '프로그래머', '테스터')),

    CONSTRAINT CK_Assignment_Date
        CHECK (AssignStartDate <= AssignEndDate)
);

PROMPT [11/11] Creating Evaluation...

CREATE TABLE Evaluation (
    EvaluationID          NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    ProjectID             VARCHAR2(8 CHAR)     NOT NULL,
    EvaluationType        VARCHAR2(10 CHAR)    NOT NULL,
    EvaluateeEmployeeID   VARCHAR2(8 CHAR)     NOT NULL,
    EvaluatorEmployeeID   VARCHAR2(8 CHAR),
    EvaluatorContactID    NUMBER(10),
    InputByEmployeeID     VARCHAR2(8 CHAR),
    WorkScore             NUMBER(1)            NOT NULL,
    WorkComment           VARCHAR2(1000 CHAR),
    CommScore             NUMBER(1)            NOT NULL,
    CommComment           VARCHAR2(1000 CHAR),
    EvaluationDate        DATE DEFAULT TRUNC(SYSDATE) NOT NULL,

    CONSTRAINT PK_Evaluation PRIMARY KEY (EvaluationID),

    CONSTRAINT FK_Eval_Evaluatee
        FOREIGN KEY (EvaluateeEmployeeID, ProjectID)
        REFERENCES Participation (EmployeeID, ProjectID),

    CONSTRAINT FK_Eval_EvaluatorEmp
        FOREIGN KEY (EvaluatorEmployeeID, ProjectID)
        REFERENCES Participation (EmployeeID, ProjectID),

    CONSTRAINT FK_Eval_EvaluatorContact
        FOREIGN KEY (EvaluatorContactID)
        REFERENCES CustomerContact (ContactID),

    CONSTRAINT FK_Eval_InputBy
        FOREIGN KEY (InputByEmployeeID, ProjectID)
        REFERENCES Participation (EmployeeID, ProjectID),

    CONSTRAINT CK_Eval_Type
        CHECK (EvaluationType IN ('고객', 'PM', '동료')),

    CONSTRAINT CK_Eval_Evaluator
        CHECK (
            (EvaluationType = '고객'
             AND EvaluatorContactID IS NOT NULL
             AND EvaluatorEmployeeID IS NULL)
            OR
            (EvaluationType IN ('PM', '동료')
             AND EvaluatorEmployeeID IS NOT NULL
             AND EvaluatorContactID IS NULL)
        ),

    CONSTRAINT CK_Eval_InputBy
        CHECK (
            (EvaluationType = '고객'
             AND InputByEmployeeID IS NOT NULL)
            OR
            (EvaluationType IN ('PM', '동료')
             AND InputByEmployeeID IS NULL)
        ),

    CONSTRAINT CK_Eval_NoSelf
        CHECK (EvaluatorEmployeeID IS NULL OR EvaluatorEmployeeID <> EvaluateeEmployeeID),

    CONSTRAINT CK_Eval_WorkScore
        CHECK (WorkScore BETWEEN 1 AND 5),

    CONSTRAINT CK_Eval_CommScore
        CHECK (CommScore BETWEEN 1 AND 5),

    CONSTRAINT UQ_Evaluation_Source
        UNIQUE (
            ProjectID,
            EvaluationType,
            EvaluateeEmployeeID,
            EvaluatorEmployeeID,
            EvaluatorContactID
        )
);

-- ============================================================
-- INDEXES
-- PK/UNIQUE indexes are created automatically by Oracle.
-- ============================================================

CREATE INDEX IDX_Career_Employee
    ON Career (EmployeeID);

CREATE INDEX IDX_EmpSkill_Skill
    ON EmployeeSkill (SkillID);

CREATE INDEX IDX_Skill_RequestedBy
    ON Skill (RequestedBy);

CREATE INDEX IDX_Contact_Customer
    ON CustomerContact (CustomerID);

CREATE INDEX IDX_Project_Customer
    ON Project (CustomerID);

CREATE INDEX IDX_Participation_Project
    ON Participation (ProjectID);

CREATE INDEX IDX_Assignment_Participation
    ON Assignment (EmployeeID, ProjectID);

CREATE INDEX IDX_Assignment_Project
    ON Assignment (ProjectID);

CREATE INDEX IDX_Eval_Evaluatee
    ON Evaluation (EvaluateeEmployeeID, ProjectID);

CREATE INDEX IDX_Eval_EvaluatorEmp
    ON Evaluation (EvaluatorEmployeeID, ProjectID);

CREATE INDEX IDX_Eval_EvaluatorContact
    ON Evaluation (EvaluatorContactID);

CREATE INDEX IDX_Eval_InputBy
    ON Evaluation (InputByEmployeeID, ProjectID);

PROMPT ============================================================
PROMPT 01_create_tables.sql completed successfully.
PROMPT ============================================================

-- Cross-table rules left for Trigger/Application validation:
-- 1) Career.EndDate < Employee.HireDate
-- 2) Career periods for the same employee must not overlap
-- 3) Assignment period must be inside project actual period
-- 4) Assignment start must be on/after Employee.HireDate
-- 5) Same Employee + Project + Role periods must not overlap
-- 6) A project has at most one PM
-- 7) Assignment target must be active developer
-- 8) Evaluation evaluatee must be active
-- 9) Customer evaluator must belong to project's customer
-- 10) PM/customer-inputter/peer role validation
-- 11) EvaluationDate must be after actual project end
-- 12) Project dates cannot be changed after evaluation exists
