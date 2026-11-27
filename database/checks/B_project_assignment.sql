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
-- 기준일(:today)을 최종 시연일 2026-12-10으로 고정해 기대 결과가 날짜에 따라 바뀌지 않게 한다.
-- (시드는 2026-11-25 ~ 2026-12-10 사이에 착수·종료·투입 경계가 없어 그 기간 어느 날로 바꿔도 결과가 같다)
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
EXEC :today := '2026-12-10';


-- ============================================================
-- [공통] 프로젝트 상태 계산 (AS-22)
-- 상태는 저장하지 않는다. 실제 종료일 = NVL(SuspendDate, EndDate)
-- 매퍼에서는 <sql id="projectStatus"> 조각으로 재사용한다.
-- ============================================================

PROMPT
PROMPT [B-01] 프로젝트 목록 + 상태
PROMPT 기대: 수행 중 12건(P2026001~P2026003, P2026008, P2026011~P2026018) / 중단 P2025013·P2026009
PROMPT       예정 P2027001~P2027003 / 나머지 35건 종료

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
PROMPT 기대: 수행 중 12 / 예정 3 / 종료 35 / 중단 2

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
PROMPT 기대: P2026001, P2026012 총 2건 (한빛캐피탈 + '시스템')

SELECT p.ProjectID, p.ProjectName
  FROM Project p
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN p.StartDate AND NVL(p.SuspendDate, p.EndDate)
   AND p.CustomerID = (SELECT CustomerID FROM Customer WHERE CustomerName = '한빛캐피탈')
   AND (p.ProjectName LIKE '%' || '시스템' || '%'
        OR p.ProjectID LIKE '%' || UPPER('시스템') || '%');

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
PROMPT 기대: 평가가 있는 종료·중단 프로젝트 35건은 1 (P2026007은 PM평가만 있어도 1)
PROMPT       P2026010(11/20 종료, 평가 전)·P2026009(중단)·수행 중·예정 프로젝트는 0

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
PROMPT [B-09] P2026012 오늘 기준 투입 목록
PROMPT 기대: 11건 (PM, PL, 설계자 2, 프로그래머 7 — 같은 이름 김지훈 2명은 직원번호로 구분)

SELECT a.AssignmentID,
       a.EmployeeID,
       e.EmployeeName,
       a.Role,
       a.AssignStartDate,
       a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = 'P2026012'
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate
 ORDER BY a.AssignStartDate, a.EmployeeID;

PROMPT
PROMPT [B-09] P2026012 현재 투입 인원 수 (COUNT DISTINCT)
PROMPT 기대: 11

SELECT COUNT(DISTINCT a.EmployeeID) AS CurrentHeadcount
  FROM Assignment a
 WHERE a.ProjectID = 'P2026012'
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;


-- ============================================================
-- [B-03] 프로젝트 등록 - 채번 (AS-17, A-공통4)
-- 실제 채번은 A의 채번 서비스가 한다. 여기서는 순서만 확인한다.
-- CounterType은 DB 및 Java 채번 코드와 동일한 '프로젝트'를 사용합니다.
-- ============================================================

PROMPT
PROMPT [B-03] 채번 → 등록을 한 트랜잭션으로 (확인 후 ROLLBACK)
PROMPT 기대: 다음 번호 P2026019 (검사 후 LastNo는 18로 복구)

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
PROMPT [B-04] DAR-005 P2026012를 2026-09-01 ~ 2027-03-31 로 줄이면 벗어나는 투입
PROMPT 기대: 12건 (착수 초기 8월에 시작한 PM·PL·분석가 2명 4건과 2027-03-31 뒤까지 이어지는 개발 인원 8건)

SELECT a.AssignmentID, a.EmployeeID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.ProjectID = 'P2026012'
   AND (   a.AssignStartDate < DATE '2026-09-01'
        OR a.AssignEndDate   > NVL(p.SuspendDate, DATE '2027-03-31'));

PROMPT
PROMPT [B-04] 새 기간에서 중단일자가 범위를 벗어나는지 (DAR-004, CHECK로도 막힘)
PROMPT 기대: P2026009 를 2026-09-01 착수로 바꾸면 SuspendDate(2026-08-14) < 착수일 → 1

SELECT COUNT(*) AS SuspendOutOfRange
  FROM Project p
 WHERE p.ProjectID = 'P2026009'
   AND p.SuspendDate IS NOT NULL
   AND NOT (DATE '2026-09-01' <= p.SuspendDate AND p.SuspendDate <= p.EndDate);


-- ============================================================
-- [B-05] 프로젝트 등록 취소 (착수 전만, DAR-020)
-- ============================================================

PROMPT
PROMPT [B-05] 취소 가능 여부: 오늘 < 착수일자
PROMPT 기대: P2027001, P2027002, P2027003만 1

SELECT p.ProjectID,
       CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN 1 ELSE 0 END AS Cancellable
  FROM Project p
 ORDER BY p.ProjectID;

PROMPT
PROMPT [B-05] 투입 → 참여 → 프로젝트 순서로 삭제 (확인 후 ROLLBACK)
PROMPT 기대: P2027001(2027년 운영·유지보수 재계약)의 투입 4행, 참여 4행, 프로젝트 1행 삭제 후 복구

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
EXEC :suspendDate := '2026-12-11';

PROMPT
PROMPT [B-06] 중단 가능 여부: 수행 중 + 착수일 <= 중단일 <= 종료일 + 중단일 >= 오늘
PROMPT 기대: P2026012 = 1

SELECT p.ProjectID,
       CASE
           WHEN p.SuspendDate IS NULL
            AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN p.StartDate AND p.EndDate
            AND TO_DATE(:suspendDate, 'YYYY-MM-DD') BETWEEN p.StartDate AND p.EndDate
            AND TO_DATE(:suspendDate, 'YYYY-MM-DD') >= TO_DATE(:today, 'YYYY-MM-DD')
           THEN 1 ELSE 0
       END AS Suspendable
  FROM Project p
 WHERE p.ProjectID = 'P2026012';

PROMPT
PROMPT [B-06] 정리 대상 미리보기 (P2026012, 중단일 2026-12-11)
PROMPT 기대: 삭제 2건 (12/14부터 프로그래머로 투입 예정이던 20210002 김지훈·20260009 박지안) / 종료일 조정 9건

SELECT a.AssignmentID, a.EmployeeID, a.Role, a.AssignStartDate, a.AssignEndDate,
       CASE
           WHEN a.AssignStartDate > TO_DATE(:suspendDate, 'YYYY-MM-DD') THEN 'DELETE'
           WHEN a.AssignEndDate   > TO_DATE(:suspendDate, 'YYYY-MM-DD') THEN 'TRIM'
       END AS Action
  FROM Assignment a
 WHERE a.ProjectID = 'P2026012'
   AND a.AssignEndDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

PROMPT
PROMPT [B-06] 실제 정리 (확인 후 ROLLBACK)
PROMPT 기대: 투입 2행 삭제, 9행 종료일 조정, 투입이 모두 없어진 참여 1행(신입 박지안) 삭제
PROMPT       (김지훈 20210002는 설계자 투입이 남아 있어 참여 유지)

SAVEPOINT b06;

SELECT ProjectID FROM Project WHERE ProjectID = 'P2026012' FOR UPDATE;

UPDATE Project
   SET SuspendDate = TO_DATE(:suspendDate, 'YYYY-MM-DD')
 WHERE ProjectID = 'P2026012';

DELETE FROM Assignment
 WHERE ProjectID = 'P2026012'
   AND AssignStartDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

UPDATE Assignment
   SET AssignEndDate = TO_DATE(:suspendDate, 'YYYY-MM-DD')
 WHERE ProjectID = 'P2026012'
   AND AssignEndDate > TO_DATE(:suspendDate, 'YYYY-MM-DD');

DELETE FROM Participation pa
 WHERE pa.ProjectID = 'P2026012'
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
PROMPT 기대: P2026009 = 1 (평가 없음) / P2025013 = 0 (PM평가가 등록되어 일자 수정 불가)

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
PROMPT 기대: 재직 개발 직원 70명은 1 / 퇴직자 8명과 비개발(마케팅·경영관리·연구개발) 직원 30명은 0

SELECT e.EmployeeID, e.EmployeeName, e.JobGroup, e.EmploymentStatus,
       CASE WHEN e.JobGroup = '개발' AND e.EmploymentStatus = '재직' THEN 1 ELSE 0 END AS Assignable
  FROM Employee e
 ORDER BY e.EmployeeID;

PROMPT
PROMPT [B-10] DAR-005 기간 검사: 20260010(신입 정성우) 을 P2026012 에 2026-07-01 ~ 2026-12-31
PROMPT 기대: OutsideProject = 1 (착수일 2026-08-03 이전), BeforeHire = 1 (입사일 2026-11-02 이전)

EXEC :employeeId := '20260010';
EXEC :projectId := 'P2026012';
EXEC :assignStartDate := '2026-07-01';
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
PROMPT 기대: 20210002(김지훈) P2026012 프로그래머 2027-01-04 ~ 2027-01-29 → 1 / 직무가 PL 이면 0

EXEC :employeeId := '20210002';
EXEC :projectId := 'P2026012';
EXEC :role := '프로그래머';
EXEC :assignStartDate := '2027-01-04';
EXEC :assignEndDate := '2027-01-29';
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
PROMPT 기대: 20210002 를 P2026012 PM 으로 → 1 (20170003 김현주가 PM) / 20170003 본인이면 0

SELECT COUNT(*) AS OtherPmCount
  FROM Assignment a
 WHERE a.ProjectID  = 'P2026012'
   AND a.Role       = 'PM'
   AND a.EmployeeID <> '20210002';

SELECT COUNT(*) AS OtherPmCount
  FROM Assignment a
 WHERE a.ProjectID  = 'P2026012'
   AND a.Role       = 'PM'
   AND a.EmployeeID <> '20170003';

PROMPT
PROMPT [B-10] 정상 등록 흐름 (확인 후 ROLLBACK)
PROMPT 20260010(신입 정성우) 을 P2027002(예정) 에 프로그래머로 → 기존 참여가 없으므로 참여 1행 + 투입 1행 추가
PROMPT 기대: 조회 결과 총 2행 (먼저 배정된 PM 송기훈 + 새 투입)

SAVEPOINT b10;

SELECT ProjectID FROM Project WHERE ProjectID = 'P2027002' FOR UPDATE;

INSERT INTO Participation (EmployeeID, ProjectID)
SELECT '20260010', 'P2027002'
  FROM dual
 WHERE NOT EXISTS (SELECT 1 FROM Participation
                    WHERE EmployeeID = '20260010' AND ProjectID = 'P2027002');

INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate)
VALUES ('20260010', 'P2027002', '프로그래머', DATE '2027-02-01', DATE '2027-05-31');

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
PROMPT 기대: 20210002 의 P2026012 프로그래머 투입 자신의 기간을 2026-12-14 ~ 2027-04-30 으로 바꾸면 0

SELECT COUNT(*) AS OverlapCount
  FROM Assignment a
 WHERE a.EmployeeID = '20210002'
   AND a.ProjectID  = 'P2026012'
   AND a.Role       = '프로그래머'
   AND a.AssignStartDate <= DATE '2027-04-30'
   AND a.AssignEndDate   >= DATE '2026-12-14'
   AND a.AssignmentID <> (SELECT AssignmentID FROM Assignment
                           WHERE EmployeeID = '20210002'
                             AND ProjectID  = 'P2026012'
                             AND Role       = '프로그래머');


-- ============================================================
-- [B-12] 투입 취소 (시작 전만, DAR-018 / 마지막 투입이면 참여도 삭제, DAR-020)
-- ============================================================

PROMPT
PROMPT [B-12] 취소 가능 여부 + 그 참여의 마지막 투입인지
PROMPT 기대: Cancellable=1은 총 13건 (수행 중 프로젝트의 12/14 이후 투입 예정 8건 + 착수 전 프로젝트 5건)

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
PROMPT 기대: 총 65명 (재직 개발 직원 70명 중 남은 투입이 없는 5명 — 사업본부장 전종훈, PM 박성진, 박서연, 윤채원, 신입 정성우 — 을 뺀 인원,
PROMPT       퇴직자는 없음 — AS-32)

SELECT DISTINCT a.EmployeeID
  FROM Assignment a
 WHERE a.AssignEndDate > TO_DATE(:today, 'YYYY-MM-DD')
 ORDER BY a.EmployeeID;

PROMPT
PROMPT [B 메서드 #4] 새 입사일자보다 먼저 시작한 투입이 있는지 (A-15 입사일자 변경, DAR-005)
PROMPT 기대: 20150005(박소연, 입사 2015-03-02)의 입사일을 2015-06-01로 바꾸면 0건 / 2025-07-01로 바꾸면 3건

SELECT COUNT(*) AS AssignmentsBeforeHire
  FROM Assignment a
 WHERE a.EmployeeID = '20150005'
   AND a.AssignStartDate < DATE '2015-06-01';

SELECT COUNT(*) AS AssignmentsBeforeHire
  FROM Assignment a
 WHERE a.EmployeeID = '20150005'
   AND a.AssignStartDate < DATE '2025-07-01';

PROMPT
PROMPT [B 메서드 #6] 프로젝트 참여자인지 (C-10 참여자 목록 권한)
PROMPT 기대: 20210004(한지원)-P2026010 = 1 / 20210004-P2026012 = 0

SELECT
    (SELECT COUNT(*) FROM Participation WHERE EmployeeID = '20210004' AND ProjectID = 'P2026010') AS InP2026010,
    (SELECT COUNT(*) FROM Participation WHERE EmployeeID = '20210004' AND ProjectID = 'P2026012') AS InP2026012
  FROM dual;

PROMPT
PROMPT [B 메서드 #7] 해당 프로젝트의 PM 인지 (C-11, C-12)
PROMPT 기대: 20150005(박소연)-P2026010 = 1 / 20210004(한지원)-P2026010 = 0

SELECT
    (SELECT COUNT(*) FROM Assignment
      WHERE EmployeeID = '20150005' AND ProjectID = 'P2026010' AND Role = 'PM') AS Is20150005Pm,
    (SELECT COUNT(*) FROM Assignment
      WHERE EmployeeID = '20210004' AND ProjectID = 'P2026010' AND Role = 'PM') AS Is20210004Pm
  FROM dual;

PROMPT
PROMPT [B 메서드 #8] 고객사 담당자가 그 프로젝트 발주처 소속인지 (C-12 고객평가, DAR-009)
PROMPT 기대: P2026010(동진정밀) 기준 동진정밀 담당자 2명(조현석, 남궁민)만 1

SELECT cc.ContactID, c.CustomerName, cc.ContactName,
       CASE WHEN cc.CustomerID = p.CustomerID THEN 1 ELSE 0 END AS BelongsToProjectCustomer
  FROM CustomerContact cc
  JOIN Customer c ON c.CustomerID = cc.CustomerID
 CROSS JOIN Project p
 WHERE p.ProjectID = 'P2026010'
 ORDER BY cc.ContactID;

PROMPT
PROMPT [B 메서드] 실제 종료일 (C-12 평가 시점 DAR-014)
PROMPT 기대: P2026009 = 2026-08-14 (중단일), P2026012 = 2027-05-31 (종료일)

SELECT p.ProjectID, NVL(p.SuspendDate, p.EndDate) AS ActualEndDate
  FROM Project p
 ORDER BY p.ProjectID;

PROMPT
PROMPT ============================================================
PROMPT B_project_assignment.sql completed.
PROMPT ============================================================
