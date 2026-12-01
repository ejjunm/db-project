-- H2 자동 테스트 전용. main cb3e9a4의 C 및 A/B 연동에 필요한 컬럼·제약조건을 반영.
-- Oracle용 운영 DDL이 아니며 실제 DB에 실행하지 않는다.
DROP ALL OBJECTS;
CREATE ALIAS MONTHS_BETWEEN FOR "com.prampt.demo.OracleDateFunctions.monthsBetween";
CREATE TABLE Employee (
 EmployeeID VARCHAR(8) PRIMARY KEY, EmployeeName VARCHAR(50) NOT NULL,
 EmploymentStatus VARCHAR(10) NOT NULL CHECK (EmploymentStatus IN ('재직','퇴직')),
 HireDate DATE DEFAULT DATE '2024-01-01' NOT NULL,
 JobGroup VARCHAR(10) DEFAULT '개발' NOT NULL, Password VARCHAR(255) DEFAULT 'test-only' NOT NULL,
 AuthLevel VARCHAR(10) DEFAULT '일반직원' NOT NULL,
 UpdatedAt DATE DEFAULT CURRENT_DATE NOT NULL
);
CREATE TABLE Career (
 CareerID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 EmployeeID VARCHAR(8) NOT NULL REFERENCES Employee(EmployeeID), CompanyName VARCHAR(100) NOT NULL,
 StartDate DATE NOT NULL, EndDate DATE NOT NULL, RoleDescription VARCHAR(100), WorkDescription VARCHAR(1000),
 CHECK (StartDate <= EndDate)
);
CREATE TABLE Skill (
 SkillID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 SkillName VARCHAR(50) NOT NULL UNIQUE, Category VARCHAR(10) NOT NULL,
 Status VARCHAR(10) DEFAULT '승인' NOT NULL CHECK (Status IN ('승인','검토중')),
 RequestedBy VARCHAR(8) REFERENCES Employee(EmployeeID),
 CreatedAt DATE DEFAULT CURRENT_DATE NOT NULL,
 CHECK (Category IN ('언어','프레임워크','DBMS','도구','디자인·편집','마케팅','연구·분석','경영지원','기타'))
);
CREATE TABLE EmployeeSkill (
 EmployeeID VARCHAR(8) NOT NULL REFERENCES Employee(EmployeeID),
 SkillID BIGINT NOT NULL REFERENCES Skill(SkillID),
 PRIMARY KEY (EmployeeID, SkillID)
);
CREATE TABLE Customer (
 CustomerID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 CustomerName VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE CustomerContact (
 ContactID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 CustomerID BIGINT NOT NULL REFERENCES Customer(CustomerID),
 ContactName VARCHAR(50) NOT NULL, ContactInfo VARCHAR(100)
);
CREATE TABLE Project (
 ProjectID VARCHAR(8) PRIMARY KEY, ProjectName VARCHAR(100) NOT NULL,
 CustomerID BIGINT NOT NULL REFERENCES Customer(CustomerID),
 StartDate DATE NOT NULL, EndDate DATE NOT NULL, SuspendDate DATE
);
CREATE TABLE Participation (
 EmployeeID VARCHAR(8) REFERENCES Employee(EmployeeID), ProjectID VARCHAR(8) REFERENCES Project(ProjectID),
 PRIMARY KEY (EmployeeID, ProjectID)
);
CREATE TABLE Assignment (
 AssignmentID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 EmployeeID VARCHAR(8) NOT NULL, ProjectID VARCHAR(8) NOT NULL,
 Role VARCHAR(10) NOT NULL, AssignStartDate DATE NOT NULL, AssignEndDate DATE NOT NULL,
 FOREIGN KEY (EmployeeID,ProjectID) REFERENCES Participation(EmployeeID,ProjectID),
 CHECK (AssignStartDate <= AssignEndDate)
);
CREATE TABLE Evaluation (
 EvaluationID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 ProjectID VARCHAR(8) NOT NULL, EvaluationType VARCHAR(10) NOT NULL,
 EvaluateeEmployeeID VARCHAR(8) NOT NULL, EvaluatorEmployeeID VARCHAR(8),
 EvaluatorContactID BIGINT REFERENCES CustomerContact(ContactID), InputByEmployeeID VARCHAR(8),
 WorkScore INTEGER NOT NULL CHECK (WorkScore BETWEEN 1 AND 5), WorkComment VARCHAR(1000),
 CommScore INTEGER NOT NULL CHECK (CommScore BETWEEN 1 AND 5), CommComment VARCHAR(1000),
 EvaluationDate DATE NOT NULL,
 FOREIGN KEY (EvaluateeEmployeeID,ProjectID) REFERENCES Participation(EmployeeID,ProjectID),
 FOREIGN KEY (EvaluatorEmployeeID,ProjectID) REFERENCES Participation(EmployeeID,ProjectID),
 FOREIGN KEY (InputByEmployeeID,ProjectID) REFERENCES Participation(EmployeeID,ProjectID),
 CONSTRAINT UQ_Evaluation_Source UNIQUE (ProjectID,EvaluationType,EvaluateeEmployeeID,EvaluatorEmployeeID,EvaluatorContactID),
 CHECK (EvaluationType IN ('고객','PM','동료')),
 CHECK ((EvaluationType='고객' AND EvaluatorContactID IS NOT NULL AND EvaluatorEmployeeID IS NULL AND InputByEmployeeID IS NOT NULL)
     OR (EvaluationType IN ('PM','동료') AND EvaluatorEmployeeID IS NOT NULL AND EvaluatorContactID IS NULL AND InputByEmployeeID IS NULL)),
 CHECK (EvaluatorEmployeeID IS NULL OR EvaluatorEmployeeID <> EvaluateeEmployeeID)
);
