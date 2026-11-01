-- ============================================================
-- MJU Database Project
-- File: database/perf/02_check_rules.sql
-- 실행 계정: prampt_perf (01_generate_data.sql 실행 후)
-- Purpose: 생성한 대량 데이터가 업무 규칙을 지키는지 확인한다.
--          규칙을 어긴 데이터로 인덱스를 측정하면 결과를 믿을 수 없기 때문이다.
--          [위반 건수]는 모두 0이어야 한다.
-- ============================================================

SET PAGESIZE 100
SET LINESIZE 200
SET FEEDBACK OFF
COLUMN CheckName FORMAT A60

VARIABLE today VARCHAR2(10)
EXEC :today := '2026-11-05';

PROMPT
PROMPT [위반 건수] 모두 0이어야 합니다

SELECT 'V-01 프로젝트에 PM이 2명 이상 (DAR-007)' AS CheckName, COUNT(*) AS Violations
  FROM (SELECT ProjectID FROM Assignment WHERE Role = 'PM'
         GROUP BY ProjectID HAVING COUNT(DISTINCT EmployeeID) > 1)
UNION ALL
SELECT 'V-02 구성원이 있는데 PM이 없는 프로젝트', COUNT(*)
  FROM (SELECT DISTINCT ProjectID FROM Participation) pa
 WHERE NOT EXISTS (SELECT 1 FROM Assignment a WHERE a.ProjectID = pa.ProjectID AND a.Role = 'PM')
UNION ALL
SELECT 'V-03 투입 기간이 프로젝트 실제 기간 밖 (DAR-005)', COUNT(*)
  FROM Assignment a JOIN Project p ON p.ProjectID = a.ProjectID
 WHERE a.AssignStartDate < p.StartDate
    OR a.AssignEndDate > NVL(p.SuspendDate, p.EndDate)
UNION ALL
SELECT 'V-04 투입 시작일이 입사일보다 빠름 (DAR-005)', COUNT(*)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE a.AssignStartDate < e.HireDate
UNION ALL
SELECT 'V-05 같은 직원·프로젝트·직무의 기간 겹침 (DAR-006)', COUNT(*)
  FROM Assignment a1
  JOIN Assignment a2
    ON a2.EmployeeID = a1.EmployeeID AND a2.ProjectID = a1.ProjectID AND a2.Role = a1.Role
   AND a2.AssignmentID > a1.AssignmentID
   AND a2.AssignStartDate <= a1.AssignEndDate AND a2.AssignEndDate >= a1.AssignStartDate
UNION ALL
SELECT 'V-06 개발 직군이 아닌 직원의 투입 (DAR-008)', COUNT(*)
  FROM Assignment a JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE e.JobGroup <> '개발'
UNION ALL
SELECT 'V-07 수행 중·예정 프로젝트에 투입된 퇴직자 (DAR-008)', COUNT(*)
  FROM Assignment a
  JOIN Project  p ON p.ProjectID  = a.ProjectID
  JOIN Employee e ON e.EmployeeID = a.EmployeeID
 WHERE e.EmploymentStatus = '퇴직'
   AND NVL(p.SuspendDate, p.EndDate) >= TO_DATE(:today, 'YYYY-MM-DD')
UNION ALL
SELECT 'V-08 투입이 하나도 없는 참여 (DAR-020)', COUNT(*)
  FROM Participation pa
 WHERE NOT EXISTS (SELECT 1 FROM Assignment a
                    WHERE a.EmployeeID = pa.EmployeeID AND a.ProjectID = pa.ProjectID)
UNION ALL
SELECT 'V-09 평가일자가 실제 종료일 이전 (DAR-014)', COUNT(*)
  FROM Evaluation ev JOIN Project p ON p.ProjectID = ev.ProjectID
 WHERE ev.EvaluationDate <= NVL(p.SuspendDate, p.EndDate)
UNION ALL
SELECT 'V-10 PM평가의 평가자가 그 프로젝트 PM이 아님 (DAR-011)', COUNT(*)
  FROM Evaluation ev
 WHERE ev.EvaluationType = 'PM'
   AND NOT EXISTS (SELECT 1 FROM Assignment a
                    WHERE a.ProjectID = ev.ProjectID
                      AND a.EmployeeID = ev.EvaluatorEmployeeID
                      AND a.Role = 'PM')
UNION ALL
SELECT 'V-11 채번 마지막 번호와 그 해 프로젝트 수가 다름', COUNT(*)
  FROM IdCounter c
 WHERE c.LastNo <> (SELECT COUNT(*) FROM Project p
                     WHERE SUBSTR(p.ProjectID, 2, 4) = TO_CHAR(c.CounterYear));

PROMPT
PROMPT [분포] 기준일(2026-11-05) 프로젝트 상태

SELECT Status, COUNT(*) AS Projects, ROUND(RATIO_TO_REPORT(COUNT(*)) OVER () * 100, 1) AS Pct
  FROM (SELECT CASE
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') < p.StartDate THEN '예정'
                   WHEN TO_DATE(:today, 'YYYY-MM-DD') <= NVL(p.SuspendDate, p.EndDate) THEN '수행 중'
                   WHEN p.SuspendDate IS NOT NULL THEN '중단'
                   ELSE '종료'
               END AS Status
          FROM Project p)
 GROUP BY Status
 ORDER BY Projects DESC;

PROMPT
PROMPT [분포] 투입 규모

SELECT ROUND(AVG(Members), 1)     AS AvgMembersPerProject,
       ROUND(AVG(Assignments), 1) AS AvgAssignmentsPerProject,
       MAX(Members)               AS MaxMembers
  FROM (SELECT ProjectID,
               COUNT(DISTINCT EmployeeID) AS Members,
               COUNT(*)                   AS Assignments
          FROM Assignment
         GROUP BY ProjectID);

SELECT OnToday AS AssignmentsOnToday,
       Total   AS AssignmentsTotal,
       ROUND(OnToday / Total * 100, 1) AS PctOnToday
  FROM (SELECT SUM(CASE WHEN TO_DATE(:today, 'YYYY-MM-DD') BETWEEN AssignStartDate AND AssignEndDate
                        THEN 1 ELSE 0 END) AS OnToday,
               COUNT(*) AS Total
          FROM Assignment);

PROMPT
PROMPT 02_check_rules.sql completed.
