-- ============================================================
-- MJU Database Project
-- File: database/checks/B_project_assignment.sql
-- DBMS: Oracle 12c+
-- Owner: B (프로젝트·투입) - 전예준
-- Purpose: B 담당 API(B-01~B-12)와 B 메서드가 쓸 규칙 검사 SQL을
--          시드 데이터(02_insert_data.sql)로 먼저 확인한다.
--
-- 실행: 01_create_tables.sql → 02_insert_data.sql 적재 후
--       SQL Developer Run Script(F5) 또는 sqlplus @B_project_assignment.sql
--
-- 바인드 변수 이름은 MyBatis 매퍼의 #{...} 이름과 맞춘다.
-- 기준일(:today)을 고정해 기대 결과가 날짜에 따라 바뀌지 않게 한다.
-- 쓰기(DML) 확인은 SAVEPOINT 안에서 하고 ROLLBACK 하므로 시드 데이터는 그대로 남는다.
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET PAGESIZE 200
SET LINESIZE 200
SET FEEDBACK ON
SET DEFINE OFF
SET SQLBLANKLINES ON

VARIABLE today VARCHAR2(10)
EXEC :today := '2026-11-05';


-- ============================================================
-- [공통] 프로젝트 상태 계산 (AS-22)
-- 상태는 저장하지 않는다. 실제 종료일 = NVL(SuspendDate, EndDate)
-- 매퍼에서는 <sql id="projectStatus"> 조각으로 재사용한다.
-- ============================================================

PROMPT
PROMPT [B-01] 프로젝트 목록 + 상태
PROMPT 기대: 수행 중 P2026001·P2026004~P2026007 / 종료 P2025001·P2026002·P2026008·P2026009 / 중단 P2026003 / 예정 P2027001·P2027002

SELECT p.ProjectID,
       p.ProjectName,
       c.CustomerName,
       p.StartDate,
       p.EndDate,
       p.SuspendDate,
       NVL(p.SuspendDate, p.EndDate) AS ActualEndDate,
       CASE
           WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN '예정'
           WHEN TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate) THEN '수행 중'
           WHEN p.SuspendDate IS NOT NULL THEN '중단'
           ELSE '종료'
       END AS Status
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 ORDER BY p.StartDate DESC, p.ProjectID;

PROMPT
PROMPT [B-01] 상태별 건수 (SFR-003-04 수행 중 프로젝트 수)
PROMPT 기대: 수행 중 5 / 예정 2 / 종료 4 / 중단 1

SELECT Status, COUNT(*) AS ProjectCount
  FROM (
        SELECT CASE
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN '예정'
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate) THEN '수행 중'
                   WHEN p.SuspendDate IS NOT NULL THEN '중단'
                   ELSE '종료'
               END AS Status
          FROM Project p
       )
 GROUP BY Status
 ORDER BY Status;

PROMPT
PROMPT [B-01] 검색 조건 예: 수행 중 + 고객사 + 검색어(프로젝트명 또는 번호) (매퍼에서는 <where><if>로 동적 조립)
PROMPT 기대: P2026001, P2026004 총 2건

SELECT p.ProjectID, p.ProjectName
  FROM Project p
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN p.StartDate AND NVL(p.SuspendDate, p.EndDate)
   AND p.CustomerID = (SELECT CustomerID FROM Customer WHERE CustomerName = '새롬물류')
   AND (p.ProjectName LIKE '%' || '물류' || '%'
        OR p.ProjectID LIKE '%' || UPPER('물류') || '%');

PROMPT
PROMPT [B-01] 프로젝트 번호로 검색 (이름을 몰라도 번호 일부로 찾기)
PROMPT 기대: P2026003 1건

SELECT p.ProjectID, p.ProjectName
  FROM Project p
 WHERE p.ProjectName LIKE '%' || 'p2026003' || '%'
    OR p.ProjectID LIKE '%' || UPPER('p2026003') || '%';


-- ============================================================
-- [B-02] 프로젝트 상세 + 평가 등록 여부 (C 메서드 #5)
-- ============================================================

PROMPT
PROMPT [B-02] 프로젝트 상세 + 평가 등록 여부
PROMPT 기대: P2026002, P2026008 HasEvaluation = 1, 나머지 0

SELECT p.ProjectID,
       p.ProjectName,
       CASE WHEN EXISTS (SELECT 1 FROM Evaluation e WHERE e.ProjectID = p.ProjectID)
            THEN 1 ELSE 0 END AS HasEvaluation
  FROM Project p
 ORDER BY p.ProjectID;


-- ============================================================
-- [B-09] 프로젝트별 투입 현황 (SFR-004-03, AS-07)
-- 인원 수는 직원 기준 중복 제거
-- ============================================================

PROMPT
PROMPT [B-09] P2026001 오늘 기준 투입 목록
PROMPT 기대: 4건 (PM, PL, 프로그래머, 테스터)

SELECT a.AssignmentID,
       a.EmployeeID,
       e.EmployeeName,
       a.Role,
       a.AssignStartDate,
       a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = 'P2026001'
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate
 ORDER BY a.AssignStartDate, a.EmployeeID;

PROMPT
PROMPT [B-09] P2026001 현재 투입 인원 수 (COUNT DISTINCT)
PROMPT 기대: 4

SELECT COUNT(DISTINCT a.EmployeeID) AS CurrentHeadcount
  FROM Assignment a
 WHERE a.ProjectID = 'P2026001'
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;


-- ============================================================
-- [B-03] 프로젝트 등록 - 채번 (AS-17, A-공통4)
-- 실제 채번은 A의 채번 서비스가 한다. 여기서는 순서만 확인한다.
-- CounterType은 DB 및 Java 채번 코드와 동일한 '프로젝트'를 사용합니다.
-- ============================================================

PROMPT
PROMPT [B-03] 채번 → 등록을 한 트랜잭션으로 (확인 후 ROLLBACK)
PROMPT 기대: 다음 번호 P2026010 (검사 후 LastNo는 9로 복구)

SAVEPOINT b03;

SELECT LastNo
  FROM IdCounter
 WHERE CounterType = '프로젝트' AND CounterYear = 2026
   FOR UPDATE;

UPDATE IdCounter
   SET LastNo = LastNo + 1
 WHERE CounterType = '프로젝트' AND CounterYear = 2026;

SELECT 'P' || 2026 || LPAD(LastNo, 3, '0') AS NextProjectID
  FROM IdCounter
 WHERE CounterType = '프로젝트' AND CounterYear = 2026;

ROLLBACK TO SAVEPOINT b03;


-- ============================================================
-- [B-04] 프로젝트 수정
-- DAR-014: 평가가 있으면 일자 수정 불가
-- DAR-005: 기존 투입이 새 기간(새 착수일 ~ 새 실제 종료일)을 벗어나면 거부
-- ============================================================

PROMPT
PROMPT [B-04] DAR-005 P2026001을 2026-08-01 ~ 2026-11-30 으로 줄이면 벗어나는 투입
PROMPT 기대: 4건 (PM·PL·프로그래머는 시작일과 종료일, 테스터는 종료일이 벗어남)

SELECT a.AssignmentID, a.EmployeeID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.ProjectID = 'P2026001'
   AND (   a.AssignStartDate < DATE '2026-08-01'
        OR a.AssignEndDate   > NVL(p.SuspendDate, DATE '2026-11-30'));

PROMPT
PROMPT [B-04] 새 기간에서 중단일자가 범위를 벗어나는지 (DAR-004, CHECK로도 막힘)
PROMPT 기대: P2026003 을 2026-06-01 착수로 바꾸면 SuspendDate(2026-05-15) < 착수일 → 1

SELECT COUNT(*) AS SuspendOutOfRange
  FROM Project p
 WHERE p.ProjectID = 'P2026003'
   AND p.SuspendDate IS NOT NULL
   AND NOT (DATE '2026-06-01' <= p.SuspendDate AND p.SuspendDate <= p.EndDate);


-- ============================================================
-- [B-05] 프로젝트 등록 취소 (착수 전만, DAR-020)
-- ============================================================

PROMPT
PROMPT [B-05] 취소 가능 여부: 오늘 < 착수일자
PROMPT 기대: P2027001, P2027002만 1

SELECT p.ProjectID,
       CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN 1 ELSE 0 END AS Cancellable
  FROM Project p
 ORDER BY p.ProjectID;

PROMPT
PROMPT [B-05] 투입 → 참여 → 프로젝트 순서로 삭제 (확인 후 ROLLBACK)
PROMPT 기대: P2027001의 투입 4행, 참여 4행, 프로젝트 1행 삭제 후 복구

SAVEPOINT b05;

DELETE FROM Assignment    WHERE ProjectID = 'P2027001';
DELETE FROM Participation WHERE ProjectID = 'P2027001';
DELETE FROM Project       WHERE ProjectID = 'P2027001'
                            AND TO_DATE(:today, 'YYYY-MM-DD') < StartDate;

ROLLBACK TO SAVEPOINT b05;


-- ============================================================
-- [B-06] 중단 처리 (SFR-003-05, DAR-004, DAR-005, DAR-020)
-- 대상: 수행 중인 프로젝트, 중단일자는 착수일 ~ 종료일 사이이고 오늘 이후
-- 정리: 중단일자보다 늦게 시작하는 투입 삭제 → 이어지는 투입은 종료일 = 중단일자
--       → 투입이 하나도 없는 참여 삭제
-- ============================================================

VARIABLE suspendDate VARCHAR2(10)
EXEC :suspendDate := '2026-11-15';

PROMPT
PROMPT [B-06] 중단 가능 여부: 수행 중 + 착수일 <= 중단일 <= 종료일 + 중단일 >= 오늘
PROMPT 기대: P2026001 = 1

SELECT p.ProjectID,
       CASE
           WHEN p.SuspendDate IS NULL
            AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN p.StartDate AND p.EndDate
            AND TO_DATE(:suspendDate, 'YYYY-MM-DD') BETWEEN p.StartDate AND p.EndDate
            AND TO_DATE(:suspendDate, 'YYYY-MM-DD') >= TO_DATE(:today, 'YYYY-MM-DD')
           THEN 1 ELSE 0
       END AS Suspendable
  FROM Project p
 WHERE p.ProjectID = 'P2026001';

PROMPT
PROMPT [B-06] 정리 대상 미리보기 (P2026001, 중단일 2026-11-15)
PROMPT 기대: 삭제 0건 / 종료일 조정 4건

SELECT a.AssignmentID, a.EmployeeID, a.Role, a.AssignStartDate, a.AssignEndDate,
       CASE
           WHEN a.AssignStartDate > TO_DATE(:suspendDate, 'YYYY-MM-DD') THEN 'DELETE'
           WHEN a.AssignEndDate   > TO_DATE(:suspendDate, 'YYYY-MM-DD') THEN 'TRIM'
       END AS Action
  FROM Assignment a
 WHERE a.ProjectID = 'P2026001'
   AND a.AssignEndDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

PROMPT
PROMPT [B-06] 실제 정리 (확인 후 ROLLBACK)

SAVEPOINT b06;

SELECT ProjectID FROM Project WHERE ProjectID = 'P2026001' FOR UPDATE;

UPDATE Project
   SET SuspendDate = TO_DATE(:suspendDate, 'YYYY-MM-DD')
 WHERE ProjectID = 'P2026001';

DELETE FROM Assignment
 WHERE ProjectID = 'P2026001'
   AND AssignStartDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

UPDATE Assignment
   SET AssignEndDate = TO_DATE(:suspendDate, 'YYYY-MM-DD')
 WHERE ProjectID = 'P2026001'
   AND AssignEndDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

DELETE FROM Participation pa
 WHERE pa.ProjectID = 'P2026001'
   AND NOT EXISTS (SELECT 1 FROM Assignment a
                    WHERE a.EmployeeID = pa.EmployeeID
                      AND a.ProjectID  = pa.ProjectID);

ROLLBACK TO SAVEPOINT b06;


-- ============================================================
-- [B-07] 중단일자 수정 / [B-08] 중단 취소
-- 평가 등록 전만 가능 (DAR-014). 정리된 투입 복원 여부는 미정 사항 #1.
-- ============================================================

PROMPT
PROMPT [B-07/B-08] 중단 수정·취소 가능 여부: 중단된 프로젝트 + 평가 없음
PROMPT 기대: P2026003 = 1

SELECT p.ProjectID,
       CASE
           WHEN p.SuspendDate IS NOT NULL
            AND NOT EXISTS (SELECT 1 FROM Evaluation e WHERE e.ProjectID = p.ProjectID)
           THEN 1 ELSE 0
       END AS SuspensionEditable
  FROM Project p
 WHERE p.SuspendDate IS NOT NULL;


-- ============================================================
-- [B-10] 투입 등록 규칙 (SFR-004-01)
-- 등록 트랜잭션 순서:
--   1) Project 행 FOR UPDATE (같은 프로젝트의 투입 쓰기를 직렬화 → DAR-006/007 경쟁 방지)
--   2) DAR-008 → DAR-005 → DAR-006 → DAR-007 검사
--   3) 참여가 없으면 Participation INSERT (DAR-020)
--   4) Assignment INSERT
-- ============================================================

VARIABLE employeeId      VARCHAR2(8)
VARIABLE projectId       VARCHAR2(8)
VARIABLE role            VARCHAR2(10 CHAR)
VARIABLE assignStartDate VARCHAR2(10)
VARIABLE assignEndDate   VARCHAR2(10)
VARIABLE assignmentId    NUMBER

PROMPT
PROMPT [B-10] DAR-008 투입 대상: 개발 직군 + 재직 (A 메서드 #1)
PROMPT 기대: 재직 개발 직원 22명은 1 / 퇴직 또는 비개발 직원 8명은 0

SELECT e.EmployeeID, e.EmployeeName, e.JobGroup, e.EmploymentStatus,
       CASE WHEN e.JobGroup = '개발' AND e.EmploymentStatus = '재직' THEN 1 ELSE 0 END AS Assignable
  FROM Employee e
 ORDER BY e.EmployeeID;

PROMPT
PROMPT [B-10] DAR-005 기간 검사: 20260001 을 P2026001 에 2025-12-01 ~ 2026-12-31
PROMPT 기대: OutsideProject = 1 (착수일 이전), BeforeHire = 1 (입사일 2026-01-05 이전)

EXEC :employeeId := '20260001';
EXEC :projectId := 'P2026001';
EXEC :assignStartDate := '2025-12-01';
EXEC :assignEndDate := '2026-12-31';

SELECT CASE
           WHEN TO_DATE(:assignStartDate, 'YYYY-MM-DD') < p.StartDate
             OR TO_DATE(:assignEndDate, 'YYYY-MM-DD') > NVL(p.SuspendDate, p.EndDate)
           THEN 1 ELSE 0
       END AS OutsideProject,
       CASE
           WHEN TO_DATE(:assignStartDate, 'YYYY-MM-DD') < e.HireDate THEN 1 ELSE 0
       END AS BeforeHire
  FROM Project p
 CROSS JOIN Employee e
 WHERE p.ProjectID = :projectId
   AND e.EmployeeID = :employeeId;

PROMPT
PROMPT [B-10] DAR-006 같은 직원·프로젝트·직무의 기간 겹침
PROMPT 기대: 20250001 프로그래머 2026-12-01 ~ 2026-12-31 → 1 / 직무가 PL 이면 0

EXEC :employeeId := '20250001';
EXEC :projectId := 'P2026001';
EXEC :role := '프로그래머';
EXEC :assignStartDate := '2026-12-01';
EXEC :assignEndDate := '2026-12-31';
EXEC :assignmentId := NULL;

SELECT COUNT(*) AS OverlapCount
  FROM Assignment a
 WHERE a.EmployeeID = :employeeId
   AND a.ProjectID  = :projectId
   AND a.Role       = :role
   AND a.AssignStartDate <= TO_DATE(:assignEndDate, 'YYYY-MM-DD')
   AND a.AssignEndDate   >= TO_DATE(:assignStartDate, 'YYYY-MM-DD')
   AND (:assignmentId IS NULL OR a.AssignmentID <> :assignmentId);

EXEC :role := 'PL';

SELECT COUNT(*) AS OverlapCount
  FROM Assignment a
 WHERE a.EmployeeID = :employeeId
   AND a.ProjectID  = :projectId
   AND a.Role       = :role
   AND a.AssignStartDate <= TO_DATE(:assignEndDate, 'YYYY-MM-DD')
   AND a.AssignEndDate   >= TO_DATE(:assignStartDate, 'YYYY-MM-DD')
   AND (:assignmentId IS NULL OR a.AssignmentID <> :assignmentId);

PROMPT
PROMPT [B-10] DAR-007 다른 직원의 PM 투입 존재
PROMPT 기대: 20250001 을 P2026001 PM 으로 → 1 (20240001 이 PM) / 20240001 본인이면 0

SELECT COUNT(*) AS OtherPmCount
  FROM Assignment a
 WHERE a.ProjectID  = 'P2026001'
   AND a.Role       = 'PM'
   AND a.EmployeeID <> '20250001';

SELECT COUNT(*) AS OtherPmCount
  FROM Assignment a
 WHERE a.ProjectID  = 'P2026001'
   AND a.Role       = 'PM'
   AND a.EmployeeID <> '20240001';

PROMPT
PROMPT [B-10] 정상 등록 흐름 (확인 후 ROLLBACK)
PROMPT 20250001 을 P2027002(예정) 에 프로그래머로 → 기존 참여가 없으므로 참여 1행 + 투입 1행 추가, 조회 결과 총 5행

SAVEPOINT b10;

SELECT ProjectID FROM Project WHERE ProjectID = 'P2027002' FOR UPDATE;

INSERT INTO Participation (EmployeeID, ProjectID)
SELECT '20250001', 'P2027002'
  FROM dual
 WHERE NOT EXISTS (SELECT 1 FROM Participation
                    WHERE EmployeeID = '20250001' AND ProjectID = 'P2027002');

INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate)
VALUES ('20250001', 'P2027002', '프로그래머', DATE '2027-02-01', DATE '2027-05-31');

SELECT pa.EmployeeID, pa.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Participation pa
  JOIN Assignment a ON a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID
 WHERE pa.ProjectID = 'P2027002';

ROLLBACK TO SAVEPOINT b10;


-- ============================================================
-- [B-11] 투입 기간 수정: B-10의 DAR-005, DAR-006을 자기 행을 빼고 재검사
-- ============================================================

PROMPT
PROMPT [B-11] 자기 행 제외 겹침 검사
PROMPT 기대: 20250001 프로그래머 투입 자신의 기간을 2026-07-20 ~ 2026-12-31 로 바꾸면 0

SELECT COUNT(*) AS OverlapCount
  FROM Assignment a
 WHERE a.EmployeeID = '20250001'
   AND a.ProjectID  = 'P2026001'
   AND a.Role       = '프로그래머'
   AND a.AssignStartDate <= DATE '2026-12-31'
   AND a.AssignEndDate   >= DATE '2026-07-20'
   AND a.AssignmentID <> (SELECT AssignmentID FROM Assignment
                           WHERE EmployeeID = '20250001'
                             AND ProjectID  = 'P2026001'
                             AND Role       = '프로그래머');


-- ============================================================
-- [B-12] 투입 취소 (시작 전만, DAR-018 / 마지막 투입이면 참여도 삭제, DAR-020)
-- ============================================================

PROMPT
PROMPT [B-12] 취소 가능 여부 + 그 참여의 마지막 투입인지
PROMPT 기대: Cancellable=1은 총 9건 (P2026007의 20260020 및 2027년 프로젝트 8건)

SELECT a.AssignmentID, a.EmployeeID, a.ProjectID, a.Role, a.AssignStartDate,
       CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') < a.AssignStartDate THEN 1 ELSE 0 END AS Cancellable,
       CASE WHEN (SELECT COUNT(*) FROM Assignment x
                   WHERE x.EmployeeID = a.EmployeeID
                     AND x.ProjectID  = a.ProjectID) = 1
            THEN 1 ELSE 0 END AS IsLastOfParticipation
  FROM Assignment a
 ORDER BY a.ProjectID, a.EmployeeID;


-- ============================================================
-- [B 메서드] A·C가 호출하는 규칙 확인 (ProjectRuleService)
-- ============================================================

PROMPT
PROMPT [B 메서드 #3] 끝나지 않은 투입(종료일 > 기준일)이 있는 직원 (A-15 직군 변경, A-18 퇴직 처리)
PROMPT 기대: 총 22명 (20240001, 20240002, 20250001, 20260001, 20260005~20260022)

SELECT DISTINCT a.EmployeeID
  FROM Assignment a
 WHERE a.AssignEndDate > TO_DATE(:today, 'YYYY-MM-DD')
 ORDER BY a.EmployeeID;

PROMPT
PROMPT [B 메서드 #4] 새 입사일자보다 먼저 시작한 투입이 있는지 (A-15 입사일자 변경, DAR-005)
PROMPT 기대: 20250001의 입사일을 2025-08-01로 바꾸면 0건 / 2026-03-01로 바꾸면 2건

SELECT COUNT(*) AS AssignmentsBeforeHire
  FROM Assignment a
 WHERE a.EmployeeID = '20250001'
   AND a.AssignStartDate < DATE '2025-08-01';

SELECT COUNT(*) AS AssignmentsBeforeHire
  FROM Assignment a
 WHERE a.EmployeeID = '20250001'
   AND a.AssignStartDate < DATE '2026-03-01';

PROMPT
PROMPT [B 메서드 #6] 프로젝트 참여자인지 (C-10 참여자 목록 권한)
PROMPT 기대: 20260001-P2026001 = 1 / 20260001-P2026003 = 0

SELECT
    (SELECT COUNT(*) FROM Participation WHERE EmployeeID = '20260001' AND ProjectID = 'P2026001') AS InP2026001,
    (SELECT COUNT(*) FROM Participation WHERE EmployeeID = '20260001' AND ProjectID = 'P2026003') AS InP2026003
  FROM dual;

PROMPT
PROMPT [B 메서드 #7] 해당 프로젝트의 PM 인지 (C-11, C-12)
PROMPT 기대: 20240001-P2026002 = 1 / 20240002-P2026002 = 0

SELECT
    (SELECT COUNT(*) FROM Assignment
      WHERE EmployeeID = '20240001' AND ProjectID = 'P2026002' AND Role = 'PM') AS Is20240001Pm,
    (SELECT COUNT(*) FROM Assignment
      WHERE EmployeeID = '20240002' AND ProjectID = 'P2026002' AND Role = 'PM') AS Is20240002Pm
  FROM dual;

PROMPT
PROMPT [B 메서드 #8] 고객사 담당자가 그 프로젝트 발주처 소속인지 (C-12 고객평가, DAR-009)
PROMPT 기대: P2026002(한빛금융) 기준 한빛금융 담당자만 1

SELECT cc.ContactID, c.CustomerName, cc.ContactName,
       CASE WHEN cc.CustomerID = p.CustomerID THEN 1 ELSE 0 END AS BelongsToProjectCustomer
  FROM CustomerContact cc
  JOIN Customer c ON c.CustomerID = cc.CustomerID
 CROSS JOIN Project p
 WHERE p.ProjectID = 'P2026002'
 ORDER BY cc.ContactID;

PROMPT
PROMPT [B 메서드] 실제 종료일 (C-12 평가 시점 DAR-014)
PROMPT 기대: P2026003 = 2026-05-15, P2026001 = 2026-12-31

SELECT p.ProjectID, NVL(p.SuspendDate, p.EndDate) AS ActualEndDate
  FROM Project p
 ORDER BY p.ProjectID;

PROMPT
PROMPT ============================================================
PROMPT B_project_assignment.sql completed.
PROMPT ============================================================
