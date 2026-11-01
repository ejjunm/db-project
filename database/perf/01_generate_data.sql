-- ============================================================
-- MJU Database Project
-- File: database/perf/01_generate_data.sql
-- 실행 계정: prampt_perf (database/01_create_tables.sql 로 빈 테이블을 만든 뒤)
-- Owner: B (프로젝트·투입) - 전예준
-- Purpose: 인덱스 실험용 대량 데이터 생성. 회사가 2015년부터 운영된 상태를 가정한다.
--
--   직원        약 2,000명 (2015~2026 입사, 개발 70%, 2024년 이전 입사자의 15% 퇴직)
--   고객사      200개, 담당자 400명
--   프로젝트    약 5,000개 (2017~2026 연 500개 + 2027 착수 30개)
--   참여·투입   프로젝트당 3~14명, 10%는 같은 프로젝트에서 직무 하나 더(겸직)
--   평가        종료된 프로젝트의 절반에 PM평가
--
-- 기준일 2026-11-05(중간발표)과 난수 시작값을 고정해서, 몇 번을 실행해도 같은 데이터가 나온다.
-- 업무 규칙은 생성 방식으로 지킨다 (02_check_rules.sql 로 위반 0건 확인):
--   PM은 프로젝트마다 정확히 1명 (첫 번째 구성원만 PM, 나머지는 PM 제외 직무)
--   투입 대상은 개발 직군, 투입 시작일 >= 입사일 (프로젝트 착수일 이전 입사자 중에서만 고름)
--   투입 기간은 프로젝트 착수일 ~ 실제 종료일(중단일 또는 종료일) 안
--   같은 직원·프로젝트·직무의 기간 겹침 없음 (겸직은 다른 직무로만)
--   퇴직자는 이미 끝난 프로젝트에만 (수행 중·예정 프로젝트에는 재직자만)
--   평가일자 > 실제 종료일, 평가자 = 그 프로젝트 PM, 자기 평가 없음
-- 비밀번호·주민번호는 로그인에 쓰지 않으므로 중복만 안 나는 가짜 값이다.
-- ============================================================

SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

DECLARE
    c_ref   CONSTANT DATE        := DATE '2026-11-05';   -- 기준일 (이 날 기준으로 수행 중·종료·예정이 정해짐)
    c_seed  CONSTANT PLS_INTEGER := 20261105;

    c_surnames  CONSTANT VARCHAR2(100 CHAR) := '김이박최정강조윤장임한오서신권황안송류홍';
    c_syllables CONSTANT VARCHAR2(200 CHAR) := '민서준지현수영진우하윤도연재은성예주태경혜승나리원';

    TYPE t_dev IS RECORD (id VARCHAR2(8), hire DATE, retired BOOLEAN);
    TYPE t_dev_tab  IS TABLE OF t_dev        INDEX BY PLS_INTEGER;
    TYPE t_num_tab  IS TABLE OF NUMBER       INDEX BY PLS_INTEGER;

    devs       t_dev_tab;   -- 개발 직군 직원, 입사일 오름차순
    customers  t_num_tab;
    v_cnt      PLS_INTEGER;

    -- lo ~ hi 사이 정수 (양 끝 포함)
    FUNCTION rnd(lo NUMBER, hi NUMBER) RETURN PLS_INTEGER IS
    BEGIN
        RETURN TRUNC(DBMS_RANDOM.VALUE(lo, hi + 1));
    END;

    FUNCTION chance(p NUMBER) RETURN BOOLEAN IS
    BEGIN
        RETURN DBMS_RANDOM.VALUE < p;
    END;

    FUNCTION person_name RETURN VARCHAR2 IS
    BEGIN
        RETURN SUBSTR(c_surnames, rnd(1, LENGTH(c_surnames)), 1)
            || SUBSTR(c_syllables, rnd(1, LENGTH(c_syllables)), 1)
            || SUBSTR(c_syllables, rnd(1, LENGTH(c_syllables)), 1);
    END;

    -- devs 중 입사일 <= d 인 마지막 위치 (이진 탐색). 0이면 해당자 없음
    FUNCTION last_hired_by(d DATE) RETURN PLS_INTEGER IS
        lo  PLS_INTEGER := 1;
        hi  PLS_INTEGER := devs.COUNT;
        mid PLS_INTEGER;
        ans PLS_INTEGER := 0;
    BEGIN
        WHILE lo <= hi LOOP
            mid := TRUNC((lo + hi) / 2);
            IF devs(mid).hire <= d THEN
                ans := mid;
                lo := mid + 1;
            ELSE
                hi := mid - 1;
            END IF;
        END LOOP;
        RETURN ans;
    END;

    PROCEDURE make_customers IS
        v_cid   NUMBER;
        v_name  VARCHAR2(50 CHAR);
        v_phone VARCHAR2(20);
    BEGIN
        FOR i IN 1 .. 200 LOOP
            INSERT INTO Customer (CustomerName)
            VALUES ('고객사' || LPAD(i, 3, '0'))
            RETURNING CustomerID INTO v_cid;
            customers(i) := v_cid;

            FOR k IN 1 .. 2 LOOP
                -- 블록 안에서 선언한 함수는 SQL 문 안에서 부를 수 없어 변수에 먼저 담는다
                v_name  := person_name;
                v_phone := '010-' || LPAD(rnd(0, 9999), 4, '0') || '-' || LPAD(rnd(0, 9999), 4, '0');
                INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo)
                VALUES (v_cid, v_name, v_phone);
            END LOOP;
        END LOOP;
    END;

    -- 연도별 167명. 입사일은 순번 순으로 커지게 해서 devs가 입사일 오름차순이 되게 한다
    PROCEDURE make_employees IS
        c_per_year CONSTANT PLS_INTEGER := 167;
        v_id      VARCHAR2(8);
        v_hire    DATE;
        v_span    NUMBER;
        v_group   VARCHAR2(10 CHAR);
        v_status  VARCHAR2(10 CHAR);
        v_auth    VARCHAR2(10 CHAR);
        v_grade   VARCHAR2(10 CHAR);
        v_edu     VARCHAR2(10 CHAR);
        v_years   NUMBER;
        v_name    VARCHAR2(50 CHAR);
        v_mgr     PLS_INTEGER := 0;
        r         NUMBER;
        n         PLS_INTEGER;
    BEGIN
        FOR y IN 2015 .. 2026 LOOP
            -- 2026년 입사자는 기준일 전까지만
            v_span := CASE WHEN y = 2026 THEN DATE '2026-10-30' - DATE '2026-01-02' ELSE 360 END;

            FOR s IN 1 .. c_per_year LOOP
                v_id   := y || LPAD(s, 4, '0');
                v_hire := TO_DATE(y || '-01-02', 'YYYY-MM-DD') + TRUNC((s - 1) * v_span / c_per_year);

                r := DBMS_RANDOM.VALUE;
                v_group := CASE WHEN r < 0.70 THEN '개발'
                                WHEN r < 0.80 THEN '마케팅'
                                WHEN r < 0.90 THEN '경영관리'
                                ELSE '연구개발' END;

                v_status := '재직';
                IF y <= 2024 AND chance(0.15) THEN
                    v_status := '퇴직';
                END IF;

                v_auth := '일반직원';
                IF v_group = '경영관리' AND v_status = '재직' AND v_mgr < 30 AND chance(0.3) THEN
                    v_auth := '경영진';
                    v_mgr := v_mgr + 1;
                END IF;

                v_years := MONTHS_BETWEEN(c_ref, v_hire) / 12;
                v_grade := NULL;
                IF v_group = '개발' AND NOT chance(0.05) THEN
                    v_grade := CASE WHEN v_years < 2 THEN '초급'
                                    WHEN v_years < 5 THEN '중급'
                                    WHEN v_years < 8 THEN '고급'
                                    ELSE '특급' END;
                END IF;

                r := DBMS_RANDOM.VALUE;
                v_edu := CASE WHEN r < 0.05 THEN '고졸 이하'
                              WHEN r < 0.20 THEN '전문학사'
                              WHEN r < 0.80 THEN '학사'
                              WHEN r < 0.97 THEN '석사'
                              ELSE '박사' END;

                v_name := person_name;
                INSERT INTO Employee (
                    EmployeeID, LoginID, Password, EmployeeName,
                    RRN_Encrypted, RRN_Hash,
                    FinalEducation, HireDate, JobGroup,
                    AuthLevel, TechGrade, EmploymentStatus
                )
                VALUES (
                    v_id, 'perf' || v_id || '@prampt.co.kr', 'PERF_NO_LOGIN', v_name,
                    'PERF_RRN_' || v_id, 'PERF_HASH_' || v_id,
                    v_edu, v_hire, v_group,
                    v_auth, v_grade, v_status
                );

                IF v_group = '개발' THEN
                    n := devs.COUNT + 1;
                    devs(n).id      := v_id;
                    devs(n).hire    := v_hire;
                    devs(n).retired := (v_status = '퇴직');
                END IF;
            END LOOP;
        END LOOP;
    END;

    PROCEDURE make_projects IS
        TYPE t_role_tab IS VARRAY(5) OF VARCHAR2(10 CHAR);
        TYPE t_str_tab  IS TABLE OF VARCHAR2(8) INDEX BY PLS_INTEGER;
        TYPE t_flag_tab IS TABLE OF BOOLEAN     INDEX BY PLS_INTEGER;
        c_roles CONSTANT t_role_tab := t_role_tab('PL', '분석가', '설계자', '프로그래머', '테스터');

        v_per_year PLS_INTEGER;
        v_pid      VARCHAR2(8);
        v_start    DATE;
        v_end      DATE;
        v_susp     DATE;
        v_actual   DATE;
        v_dur      NUMBER;
        v_pool     PLS_INTEGER;
        v_size     PLS_INTEGER;
        v_pick     PLS_INTEGER;
        v_tries    PLS_INTEGER;
        v_role     VARCHAR2(10 CHAR);
        v_role2    VARCHAR2(10 CHAR);
        v_as       DATE;
        v_ae       DATE;
        v_cust     NUMBER;
        v_ws       PLS_INTEGER;
        v_cs       PLS_INTEGER;
        v_edate    DATE;
        used       t_flag_tab;
        members    t_str_tab;
    BEGIN
        FOR y IN 2017 .. 2027 LOOP
            v_per_year := CASE WHEN y = 2027 THEN 30 ELSE 500 END;

            FOR s IN 1 .. v_per_year LOOP
                v_pid   := 'P' || y || LPAD(s, 3, '0');
                v_start := TO_DATE(y || '-01-02', 'YYYY-MM-DD') + rnd(0, CASE WHEN y = 2027 THEN 180 ELSE 330 END);
                v_end   := ADD_MONTHS(v_start, rnd(2, 12)) - 1;

                -- 착수한 프로젝트의 3%는 중단 (중단일은 착수일 ~ 종료일, 기준일을 넘지 않음)
                v_susp := NULL;
                IF v_start <= c_ref AND chance(0.03) THEN
                    v_susp := v_start + TRUNC(DBMS_RANDOM.VALUE * (LEAST(v_end, c_ref) - v_start));
                END IF;
                v_actual := NVL(v_susp, v_end);

                v_cust := customers(rnd(1, customers.COUNT));
                INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate)
                VALUES (v_pid, '프로젝트 ' || v_pid, v_cust, v_start, v_end, v_susp);

                -- 구성원: 착수일 이전 입사한 개발자 중에서 겹치지 않게 고름
                v_pool := last_hired_by(v_start);
                v_size := LEAST(rnd(3, 14), v_pool);
                used.DELETE;
                members.DELETE;

                FOR m IN 1 .. v_size LOOP
                    v_tries := 0;
                    LOOP
                        v_pick  := rnd(1, v_pool);
                        v_tries := v_tries + 1;
                        EXIT WHEN (NOT used.EXISTS(v_pick)
                                   AND (v_actual < c_ref OR NOT devs(v_pick).retired))
                               OR v_tries > 50;
                    END LOOP;

                    IF NOT used.EXISTS(v_pick)
                       AND (v_actual < c_ref OR NOT devs(v_pick).retired) THEN
                        used(v_pick) := TRUE;
                        members(members.COUNT + 1) := devs(v_pick).id;
                    END IF;
                END LOOP;

                v_dur := v_actual - v_start;

                FOR m IN 1 .. members.COUNT LOOP
                    INSERT INTO Participation (EmployeeID, ProjectID)
                    VALUES (members(m), v_pid);

                    IF m = 1 THEN
                        -- PM은 첫 번째 구성원 한 명, 프로젝트 전체 기간
                        v_role := 'PM';
                        v_as   := v_start;
                        v_ae   := v_actual;
                    ELSE
                        v_role := c_roles(rnd(1, 5));
                        v_as   := v_start  + TRUNC(DBMS_RANDOM.VALUE * v_dur * 0.3);
                        v_ae   := v_actual - TRUNC(DBMS_RANDOM.VALUE * v_dur * 0.3);
                        IF v_as > v_ae THEN
                            v_as := v_start;
                            v_ae := v_actual;
                        END IF;
                    END IF;

                    INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate)
                    VALUES (members(m), v_pid, v_role, v_as, v_ae);

                    -- 겸직: 10%는 같은 기간에 다른 직무 하나 더 (PM은 겸직하지 않음)
                    IF m > 1 AND chance(0.10) THEN
                        LOOP
                            v_role2 := c_roles(rnd(1, 5));
                            EXIT WHEN v_role2 <> v_role;
                        END LOOP;
                        INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate)
                        VALUES (members(m), v_pid, v_role2, v_as, v_ae);
                    END IF;
                END LOOP;

                -- 종료된 프로젝트의 절반에 PM평가 (PM이 나머지 구성원을 평가)
                IF v_actual < c_ref AND members.COUNT > 1 AND chance(0.5) THEN
                    FOR m IN 2 .. members.COUNT LOOP
                        v_ws    := rnd(1, 5);
                        v_cs    := rnd(1, 5);
                        v_edate := LEAST(v_actual + rnd(1, 20), c_ref);
                        INSERT INTO Evaluation (
                            ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID,
                            WorkScore, CommScore, EvaluationDate
                        )
                        VALUES (
                            v_pid, 'PM', members(m), members(1),
                            v_ws, v_cs, v_edate
                        );
                    END LOOP;
                END IF;
            END LOOP;

            INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
            VALUES ('프로젝트', y, v_per_year);
        END LOOP;
    END;

BEGIN
    SELECT COUNT(*) INTO v_cnt FROM Project;
    IF v_cnt > 0 THEN
        RAISE_APPLICATION_ERROR(-20001,
            '빈 테이블에서만 실행하세요. 00_reset.sql → 01_create_tables.sql 을 먼저 실행합니다.');
    END IF;

    DBMS_RANDOM.SEED(c_seed);
    make_customers;
    make_employees;
    make_projects;
    COMMIT;

    DBMS_OUTPUT.PUT_LINE('대량 데이터 생성 완료 (기준일 ' || TO_CHAR(c_ref, 'YYYY-MM-DD') || ')');
END;
/

-- Oracle이 데이터 양을 알아야 실제 규모에 맞는 실행 계획을 세운다
BEGIN
    DBMS_STATS.GATHER_SCHEMA_STATS(ownname => USER, cascade => TRUE);
END;
/

SELECT 'Employee'        AS TableName, COUNT(*) AS RowCount FROM Employee        UNION ALL
SELECT 'Customer',        COUNT(*) FROM Customer        UNION ALL
SELECT 'CustomerContact', COUNT(*) FROM CustomerContact UNION ALL
SELECT 'Project',         COUNT(*) FROM Project         UNION ALL
SELECT 'Participation',   COUNT(*) FROM Participation   UNION ALL
SELECT 'Assignment',      COUNT(*) FROM Assignment      UNION ALL
SELECT 'Evaluation',      COUNT(*) FROM Evaluation      UNION ALL
SELECT 'IdCounter',       COUNT(*) FROM IdCounter;

PROMPT 01_generate_data.sql completed.
