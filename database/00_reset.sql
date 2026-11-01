-- ============================================================
-- MJU Database Project
-- File: 00_reset.sql
-- DBMS: Oracle 12c+
-- Purpose:
--   Drop all project tables so the database can be rebuilt
--   cleanly with 01_create_tables.sql and 02_insert_data.sql.
--
-- Safe behavior:
--   - Drops child tables before parent tables.
--   - Ignores ORA-00942 if a table does not exist.
--   - Uses CASCADE CONSTRAINTS to remove dependent FK constraints.
--   - Uses PURGE so dropped tables do not remain in the recycle bin.
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET SERVEROUTPUT ON
SET DEFINE OFF
SET SQLBLANKLINES ON
PROMPT ============================================================
PROMPT Resetting Database Project schema...
PROMPT ============================================================


-- ============================================================
-- 1. Evaluation
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Evaluation CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Evaluation');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Evaluation does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 2. Assignment
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Assignment CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Assignment');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Assignment does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 3. Participation
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Participation CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Participation');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Participation does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 4. Project
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Project CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Project');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Project does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 5. CustomerContact
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE CustomerContact CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: CustomerContact');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: CustomerContact does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 6. Career
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Career CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Career');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Career does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 7. EmployeeSkill
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE EmployeeSkill CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: EmployeeSkill');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: EmployeeSkill does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 8. Customer
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Customer CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Customer');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Customer does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 9. IdCounter
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE IdCounter CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: IdCounter');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: IdCounter does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 10. Skill
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Skill CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Skill');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Skill does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


-- ============================================================
-- 11. Employee
-- ============================================================

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE Employee CASCADE CONSTRAINTS PURGE';
    DBMS_OUTPUT.PUT_LINE('Dropped table: Employee');
EXCEPTION
    WHEN OTHERS THEN
        IF SQLCODE = -942 THEN
            DBMS_OUTPUT.PUT_LINE('Skipped: Employee does not exist.');
        ELSE
            RAISE;
        END IF;
END;
/


PROMPT ============================================================
PROMPT Reset verification
PROMPT Expected remaining project table count: 0
PROMPT ============================================================

SELECT COUNT(*) AS RemainingProjectTables
FROM user_tables
WHERE table_name IN (
    'EMPLOYEE',
    'SKILL',
    'IDCOUNTER',
    'CUSTOMER',
    'CAREER',
    'EMPLOYEESKILL',
    'CUSTOMERCONTACT',
    'PROJECT',
    'PARTICIPATION',
    'ASSIGNMENT',
    'EVALUATION'
);


PROMPT ============================================================
PROMPT 00_reset.sql completed.
PROMPT
PROMPT Rebuild order:
PROMPT   1. 01_create_tables.sql
PROMPT   2. 02_insert_data.sql
PROMPT   3. 03_verify.sql
PROMPT ============================================================
