-- ============================================================
-- MJU Database Project
-- File: 01_create_tables.sql
-- DBMS: Oracle 12c+
-- Purpose: Create tables, declarative constraints and indexes
-- ============================================================

SET DEFINE OFF;

PROMPT [1/11] Creating Employee...

CREATE TABLE Employee (
    EmployeeID         VARCHAR2(8 CHAR)     NOT NULL,
    LoginID            VARCHAR2(20 CHAR)    NOT NULL,
    Password           VARCHAR2(255 CHAR)   NOT NULL,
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

    CONSTRAINT PK_Employee PRIMARY KEY (EmployeeID),
    CONSTRAINT UQ_Employee_LoginID UNIQUE (LoginID),
    CONSTRAINT UQ_Employee_RRNHash UNIQUE (RRN_Hash),

    CONSTRAINT CK_Employee_ID
        CHECK (REGEXP_LIKE(EmployeeID, '^[0-9]{8}$')),

    CONSTRAINT CK_Employee_LoginID
        CHECK (REGEXP_LIKE(LoginID, '^[a-z0-9]{4,20}$')),

    CONSTRAINT CK_Employee_FinalEducation
        CHECK (FinalEducation IN ('고졸 이하', '전문학사', '학사', '석사', '박사')),

    CONSTRAINT CK_Employee_JobGroup
        CHECK (JobGroup IN ('개발', '마케팅', '경영관리', '연구개발')),

    CONSTRAINT CK_Employee_AuthLevel
        CHECK (AuthLevel IN ('일반직원', '경영진')),

    CONSTRAINT CK_Employee_TechGrade
        CHECK (TechGrade IS NULL OR TechGrade IN ('초급', '중급', '고급', '특급')),

    CONSTRAINT CK_Employee_Employment
        CHECK (EmploymentStatus IN ('재직', '퇴직'))
);

PROMPT [2/11] Creating Skill...

CREATE TABLE Skill (
    SkillID       NUMBER(10) GENERATED ALWAYS AS IDENTITY,
    SkillName     VARCHAR2(50 CHAR) NOT NULL,
    Category      VARCHAR2(10 CHAR),

    CONSTRAINT PK_Skill PRIMARY KEY (SkillID),
    CONSTRAINT UQ_Skill_Name UNIQUE (SkillName),

    CONSTRAINT CK_Skill_Category
        CHECK (Category IS NULL OR Category IN ('언어', '프레임워크', 'DBMS', '도구'))
);

PROMPT [3/11] Creating IdCounter...

CREATE TABLE IdCounter (
    CounterType   VARCHAR2(10 CHAR) NOT NULL,
    CounterYear   NUMBER(4)         NOT NULL,
    LastNo        NUMBER(4)         DEFAULT 0 NOT NULL,

    CONSTRAINT PK_IdCounter PRIMARY KEY (CounterType, CounterYear),
    CONSTRAINT CK_IdCounter_Type CHECK (CounterType IN ('EMP', 'PRJ')),
    CONSTRAINT CK_IdCounter_LastNo CHECK (LastNo >= 0)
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
    EvaluationDate        DATE                 NOT NULL,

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

-- ============================================================
-- DAR-013 reinforcement for Oracle NULL semantics
-- ============================================================

CREATE UNIQUE INDEX UQ_Eval_Customer_Actual
ON Evaluation (
    CASE WHEN EvaluationType = '고객' THEN ProjectID END,
    CASE WHEN EvaluationType = '고객' THEN EvaluateeEmployeeID END,
    CASE WHEN EvaluationType = '고객' THEN EvaluatorContactID END
);

CREATE UNIQUE INDEX UQ_Eval_Employee_Actual
ON Evaluation (
    CASE WHEN EvaluationType IN ('PM', '동료') THEN ProjectID END,
    CASE WHEN EvaluationType IN ('PM', '동료') THEN EvaluationType END,
    CASE WHEN EvaluationType IN ('PM', '동료') THEN EvaluateeEmployeeID END,
    CASE WHEN EvaluationType IN ('PM', '동료') THEN EvaluatorEmployeeID END
);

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
