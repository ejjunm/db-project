-- ============================================================
-- MJU Database Project
-- File: database/perf/05_sql_tuning_compare.sql
-- 실행 계정: prampt_perf (01_generate_data.sql 실행 후)
-- Purpose: B SQL을 고치기 전(old)과 후(new)를 같은 데이터·같은 바인드 값으로 비교한다.
--          API 한 번에 보내는 SQL 수와, SQL마다 읽은 블록 수(Buffers)를 본다.
--
--   T01~T02  B-09 투입 현황      old: 프로젝트 확인 + 인원 수 + 목록 (3번)   new: 분석 함수로 한 번
--   T03~T04  B-10 규칙 검사      old: 겹침 COUNT + PM COUNT (2번)            new: EXISTS 두 개를 한 번에
--   T05~T06  B-10 참여 만들기    old: 있는지 확인 + INSERT (2번)             new: MERGE 한 번
--   T07~T08  B-11·12 잠금        old: 투입 조회 + 잠금 + 투입 재조회 (3번)    new: 투입ID로 바로 잠금 + 조회 (2번)
--   T09~T10  B-12 빈 참여 정리   old: 남은 투입 COUNT + DELETE (2번)         new: NOT EXISTS 조건 DELETE 한 번
--   T11~T12  B-04 기간 밖 투입   old: COUNT(*)                               new: EXISTS
--
-- 쓰기 문장(MERGE·DELETE·FOR UPDATE)은 실행한 뒤 ROLLBACK 해서 데이터는 그대로 둔다.
-- 각 쿼리는 두 번 실행하고 두 번째를 측정한다 (03_explain_b_queries.sql 과 같은 방식).
-- 마지막의 [정확성]은 new 분석 함수 인원 수가 old COUNT(DISTINCT) 와 모든 프로젝트에서 같은지 확인한다.
-- ============================================================

SET SERVEROUTPUT OFF
SET LINESIZE 250
SET PAGESIZE 0
SET FEEDBACK OFF
SET DEFINE OFF
SET TRIMSPOOL ON
SET ARRAYSIZE 500
COLUMN plan_table_output FORMAT A200

VARIABLE today VARCHAR2(10)
VARIABLE pid   VARCHAR2(8)
VARIABLE emp   VARCHAR2(8)
VARIABLE role  VARCHAR2(10 CHAR)
VARIABLE aid   NUMBER
VARIABLE ppid  VARCHAR2(8)
VARIABLE pemp  VARCHAR2(8)

BEGIN
    :today := '2026-11-05';
    -- 기준일에 수행 중이고 겸직자가 있는 프로젝트 중 구성원이 가장 많은 것
    SELECT ProjectID INTO :pid FROM (
        SELECT a.ProjectID FROM Assignment a JOIN Project p ON p.ProjectID = a.ProjectID
         WHERE p.StartDate <= DATE '2026-11-05' AND DATE '2026-11-05' <= NVL(p.SuspendDate, p.EndDate)
         GROUP BY a.ProjectID
        HAVING COUNT(*) > COUNT(DISTINCT a.EmployeeID)
         ORDER BY COUNT(DISTINCT a.EmployeeID) DESC, a.ProjectID)
     WHERE ROWNUM = 1;
    -- 그 프로젝트의 PM이 아닌 투입 하나
    SELECT AssignmentID, EmployeeID, Role INTO :aid, :emp, :role FROM (
        SELECT AssignmentID, EmployeeID, Role FROM Assignment
         WHERE ProjectID = :pid AND Role <> 'PM' ORDER BY AssignmentID)
     WHERE ROWNUM = 1;
    -- 참여 만들기(MERGE) 측정용: 착수 전 프로젝트와 아직 참여하지 않은 재직 개발자
    SELECT ProjectID INTO :ppid FROM (
        SELECT ProjectID FROM Project WHERE StartDate > DATE '2026-11-05' ORDER BY ProjectID)
     WHERE ROWNUM = 1;
    SELECT EmployeeID INTO :pemp FROM (
        SELECT EmployeeID FROM Employee
         WHERE JobGroup = '개발' AND EmploymentStatus = '재직'
           AND EmployeeID NOT IN (SELECT EmployeeID FROM Participation WHERE ProjectID = :ppid)
         ORDER BY EmployeeID)
     WHERE ROWNUM = 1;
END;
/

SET PAGESIZE 100
PRINT pid aid emp role ppid pemp
SET PAGESIZE 0


PROMPT
PROMPT ################################################################
PROMPT T01 [old] B-09 투입 현황 = 프로젝트 확인 + 인원 수 + 목록 (SQL 3번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T01A */ ProjectID, StartDate, EndDate, SuspendDate FROM Project WHERE ProjectID = :pid;
SELECT /*+ GATHER_PLAN_STATISTICS T01A */ ProjectID, StartDate, EndDate, SuspendDate FROM Project WHERE ProjectID = :pid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T01B */ COUNT(DISTINCT a.EmployeeID) FROM Assignment a
 WHERE a.ProjectID = :pid AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SELECT /*+ GATHER_PLAN_STATISTICS T01B */ COUNT(DISTINCT a.EmployeeID) FROM Assignment a
 WHERE a.ProjectID = :pid AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T01C */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
 ORDER BY a.AssignStartDate, a.EmployeeID, a.AssignmentID;
SELECT /*+ GATHER_PLAN_STATISTICS T01C */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
 ORDER BY a.AssignStartDate, a.EmployeeID, a.AssignmentID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT T02 [new] B-09 투입 현황 = 목록 + 인원 수(분석 함수) (SQL 1번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T02 */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate,
       COUNT(DISTINCT CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate
                           THEN a.EmployeeID END) OVER () AS CurrentHeadcount
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
 ORDER BY a.AssignStartDate, a.EmployeeID, a.AssignmentID;
SELECT /*+ GATHER_PLAN_STATISTICS T02 */ a.AssignmentID, a.EmployeeID, e.EmployeeName, a.Role, a.AssignStartDate, a.AssignEndDate,
       COUNT(DISTINCT CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate
                           THEN a.EmployeeID END) OVER () AS CurrentHeadcount
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.ProjectID = :pid
 ORDER BY a.AssignStartDate, a.EmployeeID, a.AssignmentID;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));


PROMPT
PROMPT ################################################################
PROMPT T03 [old] B-10 규칙 검사 = 겹침 COUNT + PM COUNT (SQL 2번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T03A */ COUNT(*) FROM Assignment a
 WHERE a.EmployeeID = :emp AND a.ProjectID = :pid AND a.Role = :role
   AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2026-01-01';
SELECT /*+ GATHER_PLAN_STATISTICS T03A */ COUNT(*) FROM Assignment a
 WHERE a.EmployeeID = :emp AND a.ProjectID = :pid AND a.Role = :role
   AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2026-01-01';
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T03B */ COUNT(*) FROM Assignment a
 WHERE a.ProjectID = :pid AND a.Role = 'PM' AND a.EmployeeID <> :emp;
SELECT /*+ GATHER_PLAN_STATISTICS T03B */ COUNT(*) FROM Assignment a
 WHERE a.ProjectID = :pid AND a.Role = 'PM' AND a.EmployeeID <> :emp;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT T04 [new] B-10 규칙 검사 = 겹침 EXISTS + PM EXISTS (SQL 1번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T04 */
       CASE WHEN EXISTS (SELECT 1 FROM Assignment a
                          WHERE a.EmployeeID = :emp AND a.ProjectID = :pid AND a.Role = :role
                            AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2026-01-01')
            THEN 1 ELSE 0 END AS Overlap,
       CASE WHEN EXISTS (SELECT 1 FROM Assignment a
                          WHERE a.ProjectID = :pid AND a.Role = 'PM' AND a.EmployeeID <> :emp)
            THEN 1 ELSE 0 END AS OtherPm
  FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS T04 */
       CASE WHEN EXISTS (SELECT 1 FROM Assignment a
                          WHERE a.EmployeeID = :emp AND a.ProjectID = :pid AND a.Role = :role
                            AND a.AssignStartDate <= DATE '2027-12-31' AND a.AssignEndDate >= DATE '2026-01-01')
            THEN 1 ELSE 0 END AS Overlap,
       CASE WHEN EXISTS (SELECT 1 FROM Assignment a
                          WHERE a.ProjectID = :pid AND a.Role = 'PM' AND a.EmployeeID <> :emp)
            THEN 1 ELSE 0 END AS OtherPm
  FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));


PROMPT
PROMPT ################################################################
PROMPT T05 [old] B-10 참여 만들기 = 있는지 확인 + INSERT (SQL 2번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T05A */ CASE WHEN EXISTS (SELECT 1 FROM Participation
         WHERE EmployeeID = :pemp AND ProjectID = :ppid) THEN 1 ELSE 0 END FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS T05A */ CASE WHEN EXISTS (SELECT 1 FROM Participation
         WHERE EmployeeID = :pemp AND ProjectID = :ppid) THEN 1 ELSE 0 END FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
INSERT /*+ GATHER_PLAN_STATISTICS T05B */ INTO Participation (EmployeeID, ProjectID) VALUES (:pemp, :ppid);
ROLLBACK;
INSERT /*+ GATHER_PLAN_STATISTICS T05B */ INTO Participation (EmployeeID, ProjectID) VALUES (:pemp, :ppid);
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;

PROMPT
PROMPT ################################################################
PROMPT T06 [new] B-10 참여 만들기 = MERGE (SQL 1번)
PROMPT ################################################################
SET TERMOUT OFF
MERGE /*+ GATHER_PLAN_STATISTICS T06 */ INTO Participation pa
USING (SELECT :pemp AS EmployeeID, :ppid AS ProjectID FROM dual) s
   ON (pa.EmployeeID = s.EmployeeID AND pa.ProjectID = s.ProjectID)
 WHEN NOT MATCHED THEN INSERT (EmployeeID, ProjectID) VALUES (s.EmployeeID, s.ProjectID);
ROLLBACK;
MERGE /*+ GATHER_PLAN_STATISTICS T06 */ INTO Participation pa
USING (SELECT :pemp AS EmployeeID, :ppid AS ProjectID FROM dual) s
   ON (pa.EmployeeID = s.EmployeeID AND pa.ProjectID = s.ProjectID)
 WHEN NOT MATCHED THEN INSERT (EmployeeID, ProjectID) VALUES (s.EmployeeID, s.ProjectID);
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;


PROMPT
PROMPT ################################################################
PROMPT T07 [old] B-11·12 잠금 = 투입 조회 + 프로젝트 잠금 + 투입 재조회 (SQL 3번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T07A */ AssignmentID, EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
  FROM Assignment WHERE AssignmentID = :aid;
SELECT /*+ GATHER_PLAN_STATISTICS T07A */ AssignmentID, EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
  FROM Assignment WHERE AssignmentID = :aid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T07B */ ProjectID, StartDate, EndDate, SuspendDate FROM Project WHERE ProjectID = :pid FOR UPDATE;
ROLLBACK;
SELECT /*+ GATHER_PLAN_STATISTICS T07B */ ProjectID, StartDate, EndDate, SuspendDate FROM Project WHERE ProjectID = :pid FOR UPDATE;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;
PROMPT (세 번째 문장은 첫 번째와 같은 투입 재조회)

PROMPT
PROMPT ################################################################
PROMPT T08 [new] B-11·12 잠금 = 투입ID로 프로젝트 바로 잠금 + 투입 조회 (SQL 2번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T08 */ p.ProjectID, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p
 WHERE p.ProjectID = (SELECT a.ProjectID FROM Assignment a WHERE a.AssignmentID = :aid)
   FOR UPDATE;
ROLLBACK;
SELECT /*+ GATHER_PLAN_STATISTICS T08 */ p.ProjectID, p.StartDate, p.EndDate, p.SuspendDate
  FROM Project p
 WHERE p.ProjectID = (SELECT a.ProjectID FROM Assignment a WHERE a.AssignmentID = :aid)
   FOR UPDATE;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;
PROMPT (두 번째 문장은 T07의 투입 조회와 같음)


PROMPT
PROMPT ################################################################
PROMPT T09 [old] B-12 빈 참여 정리 = 남은 투입 COUNT + (0이면) DELETE (SQL 2번)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T09A */ COUNT(*) FROM Assignment WHERE EmployeeID = :emp AND ProjectID = :pid;
SELECT /*+ GATHER_PLAN_STATISTICS T09A */ COUNT(*) FROM Assignment WHERE EmployeeID = :emp AND ProjectID = :pid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
SET TERMOUT OFF
DELETE /*+ GATHER_PLAN_STATISTICS T09B */ FROM Participation WHERE EmployeeID = :pemp AND ProjectID = :ppid;
ROLLBACK;
DELETE /*+ GATHER_PLAN_STATISTICS T09B */ FROM Participation WHERE EmployeeID = :pemp AND ProjectID = :ppid;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;

PROMPT
PROMPT ################################################################
PROMPT T10 [new] B-12 빈 참여 정리 = NOT EXISTS 조건 DELETE (SQL 1번)
PROMPT ################################################################
SET TERMOUT OFF
DELETE /*+ GATHER_PLAN_STATISTICS T10 */ FROM Participation pa
 WHERE pa.EmployeeID = :emp AND pa.ProjectID = :pid
   AND NOT EXISTS (SELECT 1 FROM Assignment a WHERE a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID);
ROLLBACK;
DELETE /*+ GATHER_PLAN_STATISTICS T10 */ FROM Participation pa
 WHERE pa.EmployeeID = :emp AND pa.ProjectID = :pid
   AND NOT EXISTS (SELECT 1 FROM Assignment a WHERE a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID);
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
ROLLBACK;


PROMPT
PROMPT ################################################################
PROMPT T11 [old] B-04 기간 밖 투입 = COUNT(*) (착수일을 종료일로 미뤄서 모든 투입이 벗어나는 경우)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T11 */ COUNT(*) FROM Assignment a
 WHERE a.ProjectID = :pid
   AND (a.AssignStartDate < (SELECT EndDate FROM Project WHERE ProjectID = :pid)
        OR a.AssignEndDate > (SELECT EndDate FROM Project WHERE ProjectID = :pid));
SELECT /*+ GATHER_PLAN_STATISTICS T11 */ COUNT(*) FROM Assignment a
 WHERE a.ProjectID = :pid
   AND (a.AssignStartDate < (SELECT EndDate FROM Project WHERE ProjectID = :pid)
        OR a.AssignEndDate > (SELECT EndDate FROM Project WHERE ProjectID = :pid));
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));

PROMPT
PROMPT ################################################################
PROMPT T12 [new] B-04 기간 밖 투입 = EXISTS (같은 조건)
PROMPT ################################################################
SET TERMOUT OFF
SELECT /*+ GATHER_PLAN_STATISTICS T12 */ CASE WHEN EXISTS (SELECT 1 FROM Assignment a
         WHERE a.ProjectID = :pid
           AND (a.AssignStartDate < (SELECT EndDate FROM Project WHERE ProjectID = :pid)
                OR a.AssignEndDate > (SELECT EndDate FROM Project WHERE ProjectID = :pid)))
       THEN 1 ELSE 0 END FROM dual;
SELECT /*+ GATHER_PLAN_STATISTICS T12 */ CASE WHEN EXISTS (SELECT 1 FROM Assignment a
         WHERE a.ProjectID = :pid
           AND (a.AssignStartDate < (SELECT EndDate FROM Project WHERE ProjectID = :pid)
                OR a.AssignEndDate > (SELECT EndDate FROM Project WHERE ProjectID = :pid)))
       THEN 1 ELSE 0 END FROM dual;
SET TERMOUT ON
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));


PROMPT
PROMPT ################################################################
PROMPT [정확성] new 분석 함수 인원 수 vs old COUNT(DISTINCT) - 모든 프로젝트, 기준일
PROMPT 기대: Mismatch 0 / MultiRoleProjects 는 같은 날 두 직무인 사람이 있는 프로젝트 수(DISTINCT 가 실제로 필요한 경우)
PROMPT ################################################################
SET PAGESIZE 100
WITH new_way AS (
    SELECT DISTINCT a.ProjectID,
           COUNT(DISTINCT CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate
                               THEN a.EmployeeID END) OVER (PARTITION BY a.ProjectID) AS Headcount
      FROM Assignment a
),
old_way AS (
    SELECT p.ProjectID,
           (SELECT COUNT(DISTINCT a.EmployeeID) FROM Assignment a
             WHERE a.ProjectID = p.ProjectID
               AND TO_DATE(:today, 'YYYY-MM-DD') BETWEEN a.AssignStartDate AND a.AssignEndDate) AS Headcount
      FROM Project p
     WHERE EXISTS (SELECT 1 FROM Assignment a WHERE a.ProjectID = p.ProjectID)
)
SELECT COUNT(*) AS ProjectsCompared,
       SUM(CASE WHEN n.Headcount <> o.Headcount THEN 1 ELSE 0 END) AS Mismatch
  FROM new_way n JOIN old_way o ON o.ProjectID = n.ProjectID;

-- 같은 날 두 직무로 투입된 사람이 있는 프로젝트 수 (DISTINCT 가 없으면 인원 수가 틀리는 경우)
SELECT COUNT(DISTINCT ProjectID) AS MultiRoleProjects
  FROM (SELECT ProjectID, EmployeeID FROM Assignment
         WHERE TO_DATE(:today, 'YYYY-MM-DD') BETWEEN AssignStartDate AND AssignEndDate
         GROUP BY ProjectID, EmployeeID HAVING COUNT(*) > 1);

PROMPT 05_sql_tuning_compare.sql completed.
