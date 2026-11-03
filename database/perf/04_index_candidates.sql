-- ============================================================
-- MJU Database Project
-- File: database/perf/04_index_candidates.sql
-- 실행 계정: prampt_perf (01_generate_data.sql 실행 후, 기존 인덱스 그대로인 상태)
-- Purpose: B 테이블 인덱스 후보를 하나씩 만들어 보고, 대상 SQL의 실행 계획과 읽은 블록 수를
--          기존 인덱스만 있을 때와 비교한다. 각 후보는 측정 후 지워서 원래 상태로 되돌린다.
--
--   후보 A  Assignment(AssignEndDate)                          특정 날짜 투입 조회 (Q12)
--   후보 C  Assignment(AssignEndDate, AssignStartDate,
--                      EmployeeID, ProjectID, Role)            Q12 를 인덱스만으로 처리 (커버링)
--   후보 D  Assignment(EmployeeID, AssignEndDate)              직원의 끝나지 않은 투입 (Q09)
--   후보 E  Project(NVL(SuspendDate, EndDate))                 수행 중 프로젝트 목록 (Q01)
--   후보 UK Assignment 유일키 (EmployeeID, ProjectID, Role, AssignStartDate)
--           를 추가하고 IDX_Assignment_Participation 을 대신하게 함   (Q07, Q09, Q10)
--   참고    Project 고객사 인덱스를 Oracle이 안 쓰는 이유 확인 (Q03)
--
-- "강제" 는 INDEX 힌트로 그 인덱스를 억지로 쓰게 한 것. Oracle이 인덱스를 안 고른 판단이 맞았는지 확인용.
-- 다른 SQL에 부작용이 없는지는 후보를 만든 상태에서 03_explain_b_queries.sql 을 실행해 비교한다.
-- 결과와 결론은 RESULTS.md 에 정리했다.
-- ============================================================

SET SERVEROUTPUT OFF
SET LINESIZE 250
SET PAGESIZE 0
SET FEEDBACK OFF
SET DEFINE OFF
SET ARRAYSIZE 500
COLUMN plan_table_output FORMAT A200

VARIABLE today VARCHAR2(10)
VARIABLE emp   VARCHAR2(8)
VARIABLE pid   VARCHAR2(8)
VARIABLE cust  NUMBER

BEGIN
    :today := '2026-11-05';
    -- 투입이 가장 많은 직원 (끝나지 않은 투입 확인에 가장 불리한 경우)
    SELECT EmployeeID INTO :emp FROM (
        SELECT EmployeeID FROM Assignment GROUP BY EmployeeID ORDER BY COUNT(*) DESC, EmployeeID)
     WHERE ROWNUM = 1;
    -- 프로젝트가 가장 많은 고객사
    SELECT CustomerID INTO :cust FROM (
        SELECT CustomerID FROM Project GROUP BY CustomerID ORDER BY COUNT(*) DESC, CustomerID)
     WHERE ROWNUM = 1;
    -- 기준일에 수행 중이고 구성원이 가장 많은 프로젝트
    SELECT ProjectID INTO :pid FROM (
        SELECT p.ProjectID FROM Project p JOIN Participation pa ON pa.ProjectID = p.ProjectID
         WHERE p.StartDate <= DATE '2026-11-05' AND DATE '2026-11-05' <= NVL(p.SuspendDate, p.EndDate)
         GROUP BY p.ProjectID ORDER BY COUNT(*) DESC, p.ProjectID)
     WHERE ROWNUM = 1;
END;
/

SET PAGESIZE 100
PRINT emp cust pid
PROMPT 측정 전 Assignment·Project 인덱스
SELECT table_name, index_name, leaf_blocks, clustering_factor
  FROM user_indexes WHERE table_name IN ('ASSIGNMENT', 'PROJECT') ORDER BY table_name, index_name;
SET PAGESIZE 0


PROMPT
PROMPT ################################################################
PROMPT 후보 A  Assignment(AssignEndDate)  -  Q12 특정 날짜 투입 조회
PROMPT ################################################################
CREATE INDEX IDX_EXP_A ON Assignment (AssignEndDate);

PROMPT ---- A: Oracle 선택
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_A1 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_A1 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT ---- A: 강제 사용
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(a IDX_EXP_A) EXP_A2 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(a IDX_EXP_A) EXP_A2 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

DROP INDEX IDX_EXP_A;


PROMPT
PROMPT ################################################################
PROMPT 후보 C  커버링 (AssignEndDate, AssignStartDate, EmployeeID, ProjectID, Role)  -  Q12
PROMPT ################################################################
CREATE INDEX IDX_EXP_C ON Assignment (AssignEndDate, AssignStartDate, EmployeeID, ProjectID, Role);

PROMPT ---- C: Oracle 선택 (기준일)
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_C1 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_C1 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT ---- C: 과거 날짜(2020-06-01) - 기준일로 만든 실행 계획을 그대로 다시 쓰는 경우
EXEC :today := '2020-06-01';
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_C1 */ a.EmployeeID, e.EmployeeName, a.ProjectID, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
EXEC :today := '2026-11-05';

DROP INDEX IDX_EXP_C;


PROMPT
PROMPT ################################################################
PROMPT 후보 D  Assignment(EmployeeID, AssignEndDate)  -  Q09 직원의 끝나지 않은 투입
PROMPT ################################################################
PROMPT ---- D 없이 (기존 IDX_Assignment_Participation)
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_D0 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_D0 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

CREATE INDEX IDX_EXP_D ON Assignment (EmployeeID, AssignEndDate);

PROMPT ---- D 있음
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_D1 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_D1 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND AssignEndDate >= TO_DATE(:today, 'YYYY-MM-DD'))
       THEN 1 ELSE 0 END FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

DROP INDEX IDX_EXP_D;


PROMPT
PROMPT ################################################################
PROMPT 후보 E  Project(NVL(SuspendDate, EndDate))  -  Q01 수행 중 프로젝트 목록
PROMPT ################################################################
CREATE INDEX IDX_EXP_E ON Project (NVL(SuspendDate, EndDate));
-- 함수 기반 인덱스는 숨은 컬럼의 통계가 있어야 Oracle이 제대로 판단한다
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'PROJECT', method_opt => 'FOR ALL HIDDEN COLUMNS SIZE AUTO', cascade => TRUE); END;
/

PROMPT ---- E: Oracle 선택
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_E1 */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD') AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_E1 */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD') AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT ---- E: 강제 사용
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(p IDX_EXP_E) EXP_E2 */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD') AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(p IDX_EXP_E) EXP_E2 */ p.ProjectID, p.ProjectName, c.CustomerName, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID
 WHERE p.StartDate <= TO_DATE(:today, 'YYYY-MM-DD') AND TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate)
 ORDER BY p.StartDate DESC, p.ProjectID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

DROP INDEX IDX_EXP_E;
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'PROJECT', cascade => TRUE); END;
/


PROMPT
PROMPT ################################################################
PROMPT 참고  Project 고객사 인덱스 (IDX_Project_Customer)  -  Q03 고객사별 프로젝트
PROMPT ################################################################
PROMPT ---- Oracle 선택
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_Q3A */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID WHERE p.CustomerID = :cust;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_Q3A */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID WHERE p.CustomerID = :cust;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT ---- 강제 사용
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(p IDX_PROJECT_CUSTOMER) EXP_Q3B */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID WHERE p.CustomerID = :cust;
SELECT /*+ GATHER_PLAN_STATISTICS INDEX(p IDX_PROJECT_CUSTOMER) EXP_Q3B */ p.ProjectID, p.ProjectName, c.CustomerName
  FROM Project p JOIN Customer c ON c.CustomerID = p.CustomerID WHERE p.CustomerID = :cust;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));


PROMPT
PROMPT ################################################################
PROMPT 후보 UK  투입 유일키로 IDX_Assignment_Participation 대체  -  Q07, Q10
PROMPT ################################################################
ALTER TABLE Assignment ADD CONSTRAINT UQ_Assignment_RoleStart UNIQUE (EmployeeID, ProjectID, Role, AssignStartDate);
DROP INDEX IDX_Assignment_Participation;

PROMPT ---- UK: Q07 기간 겹침 검사
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_UK7 */ COUNT(*) FROM Assignment a
 WHERE a.EmployeeID = :emp AND a.ProjectID = (SELECT MIN(ProjectID) FROM Assignment WHERE EmployeeID = :emp)
   AND a.Role = 'PM' AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2017-01-01';
SELECT /*+ GATHER_PLAN_STATISTICS EXP_UK7 */ COUNT(*) FROM Assignment a
 WHERE a.EmployeeID = :emp AND a.ProjectID = (SELECT MIN(ProjectID) FROM Assignment WHERE EmployeeID = :emp)
   AND a.Role = 'PM' AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2017-01-01';
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT ---- UK: Q10 PM 여부
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS EXP_UK10 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND ProjectID = :pid AND Role = 'PM')
       THEN 1 ELSE 0 END FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS EXP_UK10 */ CASE WHEN EXISTS (
         SELECT 1 FROM Assignment WHERE EmployeeID = :emp AND ProjectID = :pid AND Role = 'PM')
       THEN 1 ELSE 0 END FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

-- 원래대로 되돌림
ALTER TABLE Assignment DROP CONSTRAINT UQ_Assignment_RoleStart DROP INDEX;
CREATE INDEX IDX_Assignment_Participation ON Assignment (EmployeeID, ProjectID);


PROMPT
SET PAGESIZE 100
PROMPT 측정 후 Assignment·Project 인덱스 (측정 전과 같아야 함)
SELECT table_name, index_name
  FROM user_indexes WHERE table_name IN ('ASSIGNMENT', 'PROJECT') ORDER BY table_name, index_name;

PROMPT 04_index_candidates.sql completed.
