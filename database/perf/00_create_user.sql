-- ============================================================
-- MJU Database Project
-- File: database/perf/00_create_user.sql
-- 실행 계정: SYSTEM (FREEPDB1)
-- Purpose: 인덱스 실험용 대량 데이터 계정(prampt_perf)을 만든다.
--          시연용 데이터(prampt 계정)와 섞이지 않게 계정을 분리한다.
-- ============================================================

SET DEFINE OFF

CREATE USER prampt_perf IDENTIFIED BY prampt
    DEFAULT TABLESPACE users
    QUOTA UNLIMITED ON users;

GRANT CREATE SESSION, CREATE TABLE, CREATE SEQUENCE, CREATE VIEW, CREATE PROCEDURE TO prampt_perf;

-- 실행 계획과 실제 읽은 블록 수(DBMS_XPLAN.DISPLAY_CURSOR)를 보려면 V$ 뷰 조회 권한이 필요하다
GRANT SELECT_CATALOG_ROLE TO prampt_perf;

PROMPT prampt_perf 계정을 만들었습니다. 이제 prampt_perf 로 01_create_tables.sql 을 실행하세요.
