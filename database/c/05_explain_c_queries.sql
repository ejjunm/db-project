-- ============================================================
-- MJU Database Project
-- File: database/c/05_explain_c_queries.sql
-- 실행 계정: prampt_perf (database/perf/01_generate_data.sql 실행 후. 계정·데이터 준비는 database/perf/README.md)
-- Purpose: C 담당 매퍼 SQL을 앱과 같은 조건(바인드 변수)으로 두 번 실행하고
--          두 번째 실행의 실제 실행 계획과 읽은 블록 수(Buffers)를 확인한다. 읽는 법은 database/perf/03_explain_b_queries.sql 과 같다.
-- ============================================================
SET SERVEROUTPUT OFF
SET LINESIZE 250
SET PAGESIZE 0
SET FEEDBACK OFF
SET DEFINE OFF
SET TRIMSPOOL ON
SET ARRAYSIZE 500
VARIABLE today VARCHAR2(10)
VARIABLE dfrom VARCHAR2(10)
VARIABLE dto   VARCHAR2(10)
VARIABLE pid   VARCHAR2(8)
VARIABLE pm    VARCHAR2(8)
VARIABLE emp   VARCHAR2(8)
VARIABLE emp2  VARCHAR2(8)
VARIABLE viewer VARCHAR2(8)
-- 측정 대상: 평가가 있는 종료 프로젝트 중 구성원이 가장 많은 것, 그 PM, 투입 이력이 가장 많은 직원
BEGIN
    :today := '2026-11-05'; :dfrom := '2026-01-01'; :dto := '2026-12-31'; :viewer := '00000000';
    SELECT ProjectID INTO :pid FROM (
        SELECT pa.ProjectID FROM Participation pa
         WHERE EXISTS (SELECT 1 FROM Evaluation v WHERE v.ProjectID = pa.ProjectID)
         GROUP BY pa.ProjectID ORDER BY COUNT(*) DESC, pa.ProjectID) WHERE ROWNUM = 1;
    SELECT EmployeeID INTO :pm FROM Assignment WHERE ProjectID = :pid AND Role = 'PM';
    SELECT EmployeeID INTO :emp2 FROM (SELECT EmployeeID FROM Assignment WHERE ProjectID = :pid AND Role <> 'PM' ORDER BY EmployeeID) WHERE ROWNUM = 1;
    SELECT EmployeeID INTO :emp FROM (SELECT EmployeeID FROM Assignment GROUP BY EmployeeID ORDER BY COUNT(*) DESC, EmployeeID) WHERE ROWNUM = 1;
END;
/
SET PAGESIZE 100
PRINT pid pm emp emp2
SET PAGESIZE 0

PROMPT
PROMPT ################################################################
PROMPT C10 참여자 목록 (ProjectPeopleMapper.members)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ DISTINCT pa.EmployeeID, e.EmployeeName, a.Role
  FROM Participation pa JOIN Employee e ON e.EmployeeID = pa.EmployeeID
  LEFT JOIN Assignment a ON a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID
 WHERE pa.ProjectID = :pid AND e.EmploymentStatus = '재직'
 ORDER BY pa.EmployeeID, a.Role;
SELECT /*+ GATHER_PLAN_STATISTICS */ DISTINCT pa.EmployeeID, e.EmployeeName, a.Role
  FROM Participation pa JOIN Employee e ON e.EmployeeID = pa.EmployeeID
  LEFT JOIN Assignment a ON a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID
 WHERE pa.ProjectID = :pid AND e.EmploymentStatus = '재직'
 ORDER BY pa.EmployeeID, a.Role;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C11 발주처 담당자 (ProjectPeopleMapper.contacts)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ cc.ContactID, cc.ContactName
  FROM Project p JOIN CustomerContact cc ON cc.CustomerID = p.CustomerID
 WHERE p.ProjectID = :pid ORDER BY cc.ContactName, cc.ContactID;
SELECT /*+ GATHER_PLAN_STATISTICS */ cc.ContactID, cc.ContactName
  FROM Project p JOIN CustomerContact cc ON cc.CustomerID = p.CustomerID
 WHERE p.ProjectID = :pid ORDER BY cc.ContactName, cc.ContactID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C12 중복 출처 검사 (EvaluationMapper.countSource, PM평가)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM Evaluation
 WHERE ProjectID = :pid AND EvaluationType = 'PM' AND EvaluateeEmployeeID = :emp2 AND EvaluatorEmployeeID = :pm;
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM Evaluation
 WHERE ProjectID = :pid AND EvaluationType = 'PM' AND EvaluateeEmployeeID = :emp2 AND EvaluatorEmployeeID = :pm;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C13 내가 작성한 평가 (EvaluationMapper.writtenBy)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE (v.EvaluatorEmployeeID = :pm OR v.InputByEmployeeID = :pm) AND v.EvaluateeEmployeeID != :pm
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE (v.EvaluatorEmployeeID = :pm OR v.InputByEmployeeID = :pm) AND v.EvaluateeEmployeeID != :pm
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C14 직원별 평가 목록 (EvaluationMapper.results employeeId)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE v.EvaluateeEmployeeID != :viewer AND v.EvaluateeEmployeeID = :emp
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE v.EvaluateeEmployeeID != :viewer AND v.EvaluateeEmployeeID = :emp
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C14 직원별 평균 (EvaluationMapper.averages employeeId)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v WHERE v.EvaluateeEmployeeID != :viewer AND v.EvaluateeEmployeeID = :emp
 GROUP BY v.EvaluationType ORDER BY v.EvaluationType;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v WHERE v.EvaluateeEmployeeID != :viewer AND v.EvaluateeEmployeeID = :emp
 GROUP BY v.EvaluationType ORDER BY v.EvaluationType;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C14 프로젝트별 평가 목록 (EvaluationMapper.results projectId)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE v.EvaluateeEmployeeID != :viewer AND v.ProjectID = :pid
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationID, v.ProjectID, p.ProjectName, v.EvaluationType, v.EvaluateeEmployeeID, e.EmployeeName,
       v.WorkScore, v.WorkComment, v.CommScore, v.CommComment, v.EvaluationDate
  FROM Evaluation v JOIN Project p ON p.ProjectID = v.ProjectID JOIN Employee e ON e.EmployeeID = v.EvaluateeEmployeeID
 WHERE v.EvaluateeEmployeeID != :viewer AND v.ProjectID = :pid
 ORDER BY v.EvaluationDate DESC, v.EvaluationID DESC;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C14 프로젝트별 평균 (EvaluationMapper.averages projectId)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v WHERE v.EvaluateeEmployeeID != :viewer AND v.ProjectID = :pid
 GROUP BY v.EvaluationType ORDER BY v.EvaluationType;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v WHERE v.EvaluateeEmployeeID != :viewer AND v.ProjectID = :pid
 GROUP BY v.EvaluationType ORDER BY v.EvaluationType;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT B연동 평가 존재 여부 (EvaluationMapper.countByProject)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM Evaluation WHERE ProjectID = :pid;
SELECT /*+ GATHER_PLAN_STATISTICS */ COUNT(*) FROM Evaluation WHERE ProjectID = :pid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C16 직원별 참여 이력 (HistoryMapper.byEmployee)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.ProjectID, p.ProjectName, a.Role,
       a.AssignStartDate, a.AssignEndDate, COALESCE(p.SuspendDate, p.EndDate)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.EmployeeID = :emp ORDER BY a.AssignStartDate, a.AssignEndDate, a.ProjectID, a.AssignmentID;
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.ProjectID, p.ProjectName, a.Role,
       a.AssignStartDate, a.AssignEndDate, COALESCE(p.SuspendDate, p.EndDate)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.EmployeeID = :emp ORDER BY a.AssignStartDate, a.AssignEndDate, a.ProjectID, a.AssignmentID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C17 특정 날짜 투입 현황 (HistoryMapper.onDate)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.ProjectID, p.ProjectName, a.Role,
       a.AssignStartDate, a.AssignEndDate, COALESCE(p.SuspendDate, p.EndDate)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.AssignStartDate <= TO_DATE(:today,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:today,'YYYY-MM-DD')
 ORDER BY a.EmployeeID, a.ProjectID, a.AssignStartDate, a.AssignmentID;
SELECT /*+ GATHER_PLAN_STATISTICS */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.ProjectID, p.ProjectName, a.Role,
       a.AssignStartDate, a.AssignEndDate, COALESCE(p.SuspendDate, p.EndDate)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.AssignStartDate <= TO_DATE(:today,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:today,'YYYY-MM-DD')
 ORDER BY a.EmployeeID, a.ProjectID, a.AssignStartDate, a.AssignmentID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C18 인센티브 투입 (IncentiveMapper.assignments, 1년)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ e.EmployeeID, e.EmployeeName, e.EmploymentStatus,
       CASE WHEN e.EmploymentStatus = '퇴직' THEN NULL ELSE FLOOR(
         NVL((SELECT SUM(MONTHS_BETWEEN(c.EndDate + 1, c.StartDate)) FROM Career c WHERE c.EmployeeID = e.EmployeeID), 0)
         + GREATEST(MONTHS_BETWEEN(CAST(TO_DATE(:today,'YYYY-MM-DD') AS DATE) + 1, e.HireDate), 0)) END,
       a.AssignmentID, a.ProjectID, p.ProjectName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE 1 = 1 AND a.AssignStartDate <= TO_DATE(:dto,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:dfrom,'YYYY-MM-DD')
 ORDER BY e.EmployeeID, a.ProjectID, a.AssignStartDate, a.AssignmentID;
SELECT /*+ GATHER_PLAN_STATISTICS */ e.EmployeeID, e.EmployeeName, e.EmploymentStatus,
       CASE WHEN e.EmploymentStatus = '퇴직' THEN NULL ELSE FLOOR(
         NVL((SELECT SUM(MONTHS_BETWEEN(c.EndDate + 1, c.StartDate)) FROM Career c WHERE c.EmployeeID = e.EmployeeID), 0)
         + GREATEST(MONTHS_BETWEEN(CAST(TO_DATE(:today,'YYYY-MM-DD') AS DATE) + 1, e.HireDate), 0)) END,
       a.AssignmentID, a.ProjectID, p.ProjectName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE 1 = 1 AND a.AssignStartDate <= TO_DATE(:dto,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:dfrom,'YYYY-MM-DD')
 ORDER BY e.EmployeeID, a.ProjectID, a.AssignStartDate, a.AssignmentID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT C18 인센티브 평균 (IncentiveMapper.averages, 1년)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v
 WHERE v.EvaluateeEmployeeID != :viewer
   AND EXISTS (SELECT 1 FROM Assignment a WHERE a.EmployeeID = v.EvaluateeEmployeeID AND a.ProjectID = v.ProjectID
               AND a.AssignStartDate <= TO_DATE(:dto,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:dfrom,'YYYY-MM-DD'))
 GROUP BY v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType
 ORDER BY v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType;
SELECT /*+ GATHER_PLAN_STATISTICS */ v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType, COUNT(*), ROUND(AVG(v.WorkScore), 2), ROUND(AVG(v.CommScore), 2)
  FROM Evaluation v
 WHERE v.EvaluateeEmployeeID != :viewer
   AND EXISTS (SELECT 1 FROM Assignment a WHERE a.EmployeeID = v.EvaluateeEmployeeID AND a.ProjectID = v.ProjectID
               AND a.AssignStartDate <= TO_DATE(:dto,'YYYY-MM-DD') AND a.AssignEndDate >= TO_DATE(:dfrom,'YYYY-MM-DD'))
 GROUP BY v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType
 ORDER BY v.EvaluateeEmployeeID, v.ProjectID, v.EvaluationType;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
