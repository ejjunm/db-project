-- C-02 / C-03 기술 등록·수정 SQL 시연. D의 01_create_tables.sql 실행 후 사용.
-- SQL Developer에서 스크립트 실행(F5). 만든 행은 마지막에 롤백한다.
SET SERVEROUTPUT ON;
SET DEFINE OFF;

DECLARE
    v_skill_id Skill.SkillID%TYPE;
    v_name Skill.SkillName%TYPE := 'C_DEMO_' || TO_CHAR(SYSTIMESTAMP, 'YYYYMMDDHH24MISSFF6');
    v_category Skill.Category%TYPE;
BEGIN
    SAVEPOINT c_skill_demo;
    INSERT INTO Skill (SkillName, Category)
    VALUES (v_name, '언어') RETURNING SkillID INTO v_skill_id;
    DBMS_OUTPUT.PUT_LINE('C-02 INSERT OK: SkillID=' || v_skill_id);

    UPDATE Skill SET Category = '도구' WHERE SkillID = v_skill_id;
    SELECT Category INTO v_category FROM Skill WHERE SkillID = v_skill_id;
    IF v_category <> '도구' THEN RAISE_APPLICATION_ERROR(-20001, 'C-03 update failed'); END IF;
    DBMS_OUTPUT.PUT_LINE('C-03 UPDATE OK');

    BEGIN
        INSERT INTO Skill (SkillName, Category) VALUES (v_name, '언어');
        RAISE_APPLICATION_ERROR(-20002, 'Duplicate name was accepted');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE <> -1 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('DAR-022 UNIQUE OK');
    END;

    BEGIN
        UPDATE Skill SET Category = '잘못된분류' WHERE SkillID = v_skill_id;
        RAISE_APPLICATION_ERROR(-20003, 'Invalid category was accepted');
    EXCEPTION WHEN OTHERS THEN
        IF SQLCODE <> -2290 THEN RAISE; END IF;
        DBMS_OUTPUT.PUT_LINE('DAR-017 CHECK OK');
    END;

    ROLLBACK TO c_skill_demo;
    DBMS_OUTPUT.PUT_LINE('Demo rows rolled back. Identity numbers may have gaps.');
EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO c_skill_demo;
    RAISE;
END;
/
