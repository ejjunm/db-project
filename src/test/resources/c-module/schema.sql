-- H2 자동 테스트 전용. D 담당 a2b8ba6 DDL의 C 관련 컬럼·키를 반영한 최소 스키마.
-- Oracle용 운영 DDL이 아니며 실제 DB에 실행하지 않는다.
DROP ALL OBJECTS;
CREATE TABLE Employee (
 EmployeeID VARCHAR(8) PRIMARY KEY, EmployeeName VARCHAR(50) NOT NULL,
 EmploymentStatus VARCHAR(10) NOT NULL CHECK (EmploymentStatus IN ('재직','퇴직'))
);
CREATE TABLE Skill (
 SkillID BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
 SkillName VARCHAR(50) NOT NULL UNIQUE, Category VARCHAR(10),
 CHECK (Category IS NULL OR Category IN ('언어','프레임워크','DBMS','도구'))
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
 FOREIGN KEY (InputByEmployeeID,ProjectID) REFERENCES Participation(EmployeeID,ProjectID)
);
