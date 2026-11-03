-- ============================================================
-- MJU Database Project
-- File: database/perf/03_explain_b_queries.sql
-- 실행 계정: prampt_perf (01_generate_data.sql 실행 후)
-- Purpose: B 담당 주요 SQL을 앱과 같은 방식(바인드 변수)으로 실행하고
--          실제 실행 계획과 읽은 블록 수(Buffers)를 확인한다.
--
-- 읽는 법 (DBMS_XPLAN ALLSTATS LAST)
--   Operation   TABLE ACCESS FULL = 테이블 전체 읽기 / INDEX RANGE SCAN·UNIQUE SCAN = 인덱스 사용
--   A-Rows      그 단계에서 실제로 나온 행 수
--   Buffers     그 단계까지 읽은 블록 수 (작을수록 좋음, 인덱스 효과를 비교하는 기준)
--   Predicate   access = 인덱스로 찾은 조건 / filter = 읽은 뒤 걸러낸 조건
--
-- 2026-11-01 기준 매퍼 SQL(튜닝 전)이다. 이후 고친 SQL과의 비교는 05_sql_tuning_compare.sql 에 있다.
-- 쿼리 결과 행은 TERMOUT OFF로 숨기고 실행 계획만 출력한다.
-- 각 쿼리는 두 번 실행하고 두 번째 실행을 측정한다 (첫 실행의 하드 파싱·블록 정리 영향 제거,
-- 인덱스를 막 바꾼 직후 실행 계획을 못 가져오는 문제 방지).
-- 쿼리는 매퍼 XML(ProjectMapper.xml, AssignmentMapper.xml)의 SQL과 같은 조건을 쓴다.
-- 인덱스를 바꾼 뒤 다시 실행해서 Buffers를 비교한다.
-- ============================================================

SET SERVEROUTPUT OFF
SET LINESIZE 250
SET PAGESIZE 0
SET FEEDBACK OFF
SET DEFINE OFF
SET TRIMSPOOL ON
-- 한 번에 가져오는 행 수. 기본값(15)이면 가져올 때마다 같은 블록을 다시 읽어 Buffers가 부풀려진다
SET ARRAYSIZE 500

VARIABLE today VARCHAR2(10)
VARIABLE pid   VARCHAR2(8)
VARIABLE pm    VARCHAR2(8)
VARIABLE emp   VARCHAR2(8)
VARIABLE role  VARCHAR2(10 CHAR)
VARIABLE cust  NUMBER

-- 측정 대상: 기준일에 수행 중이고 구성원이 가장 많은 프로젝트, 그 PM, PM이 아닌 구성원 한 명
BEGIN
    :today := '2026-11-05';
    SELECT ProjectID, CustomerID INTO :pid, :cust FROM (
        SELECT p.ProjectID, p.CustomerID
          FROM Project p JOIN Participation pa ON pa.ProjectID = p.ProjectID
         WHERE p.StartDate <= DATE '2026-11-05' AND DATE '2026-11-05' <= NVL(p.SuspendDate, p.EndDate)
         GROUP BY p.ProjectID, p.CustomerID
         ORDER BY COUNT(*) DESC, p.ProjectID)
     WHERE ROWNUM = 1;
    SELECT EmployeeID INTO :pm FROM Assignment WHERE ProjectID = :pid AND Role = 'PM';
    SELECT EmployeeID, Role INTO :emp, :role FROM (
        SELECT EmployeeID, Role FROM Assignment
         WHERE ProjectID = :pid AND Role <> 'PM'
         ORDER BY EmployeeID, AssignmentID)
     WHERE ROWNUM = 1;
END;
/

SET PAGESIZE 100
PRINT pid pm emp role cust
SET PAGESIZE 0

PROMPT
PROMPT ################################################################
PROMPT Q01 프로젝트 목록 - 수행 중 (ProjectMapper.search, status=IN_PROGRESS)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD')
   AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD')
   AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q02 상태별 건수 (ProjectMapper.countByStatus)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ Status, COUNT(*)
  FROM (SELECT CASE
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN 'PLANNED'
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate) THEN 'IN_PROGRESS'
                   WHEN p.SuspendDate IS NOT NULL THEN 'SUSPENDED'
                   ELSE 'COMPLETED'
               END AS Status
          FROM Project p)
 GROUP BY Status;
SELECT /*+ GATHER_PLAN_STATISTICS */ Status, COUNT(*)
  FROM (SELECT CASE
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN 'PLANNED'
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate) THEN 'IN_PROGRESS'
                   WHEN p.SuspendDate IS NOT NULL THEN 'SUSPENDED'
                   ELSE 'COMPLETED'
               END AS Status
          FROM Project p)
 GROUP BY Status;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q03 프로젝트 목록 - 고객사 조건 (ProjectMapper.search, customerId)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.CustomerID = :cust;
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.CustomerID = :cust;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q04 프로젝트 상세 (ProjectMapper.findById)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.ProjectID = :pid;
SELECT /*+ GATHER_PLAN_STATISTICS */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p
  JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.ProjectID = :pid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q05 프로젝트별 오늘 투입 목록 (AssignmentMapper.findByProject, current=true)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q06 현재 투입 인원 (AssignmentMapper.countHeadcount)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(DISTINCT a.EmployeeID)
  FROM Assignment a
 WHERE a.ProjectID = :pid
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(DISTINCT a.EmployeeID)
  FROM Assignment a
 WHERE a.ProjectID = :pid
   AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q07 기간 겹침 검사 DAR-006 (AssignmentMapper.countOverlap)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*)
  FROM Assignment a
 WHERE a.EmployeeID = :emp
   AND a.ProjectID  = :pid
   AND a.Role       = :role
   AND a.AssignStartDate <= DATE '2027-12-31'
   AND a.AssignEndDate   >= DATE '2026-01-01';
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*)
  FROM Assignment a
 WHERE a.EmployeeID = :emp
   AND a.ProjectID  = :pid
   AND a.Role       = :role
   AND a.AssignStartDate <= DATE '2027-12-31'
   AND a.AssignEndDate   >= DATE '2026-01-01';
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q08 다른 PM 존재 DAR-007 (AssignmentMapper.countOtherPm)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*)
  FROM Assignment a
 WHERE a.ProjectID  = :pid
   AND a.Role       = 'PM'
   AND a.EmployeeID <> :emp;
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*)
  FROM Assignment a
 WHERE a.ProjectID  = :pid
   AND a.Role       = 'PM'
   AND a.EmployeeID <> :emp;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q09 직원의 끝나지 않은 투입 (AssignmentMapper.existsOpenAssignment)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment
          WHERE EmployeeID = :emp
            AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END
  FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment
          WHERE EmployeeID = :emp
            AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END
  FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q10 PM 여부 (AssignmentMapper.isProjectManager)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment
          WHERE EmployeeID = :pm
            AND ProjectID  = :pid
            AND Role       = 'PM')
       THEN 1 ELSE 0 END
  FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment
          WHERE EmployeeID = :pm
            AND ProjectID  = :pid
            AND Role       = 'PM')
       THEN 1 ELSE 0 END
  FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q11 평가 등록 여부 (StubMapper.existsEvaluation, B-02·B-04 수정 제한)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Evaluation WHERE ProjectID = :pid)
       THEN 1 ELSE 0 END
  FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS */ CASE WHEN EXISTS (
         SELECT 1 FROM Evaluation WHERE ProjectID = :pid)
       THEN 1 ELSE 0 END
  FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT Q12 특정 날짜에 투입 중인 전체 목록 (C 담당 이력 조회, B 테이블 사용)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT 03_explain_b_queries.sql completed.
