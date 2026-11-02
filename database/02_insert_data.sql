-- ============================================================
-- MJU Database Project
-- File: 02_insert_data.sql
-- DBMS: Oracle 12c+
-- Purpose: Insert initial/test data
--
-- IMPORTANT:
-- 시연용 가상 개인정보를 사용합니다.
-- Password / RRN_Encrypted / RRN_Hash는 SeedCryptoTool로 생성했습니다.
-- 실행 시 백엔드와 동일한 암호화 키를 사용해야 합니다.
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET DEFINE OFF
SET SQLBLANKLINES ON
-- ============================================================
-- 1. IdCounter
-- ============================================================

-- 연도별 마지막 프로젝트 번호
INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('프로젝트', 2025, 1);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('프로젝트', 2026, 9);

INSERT INTO IdCounter (CounterType, CounterYear, LastNo)
VALUES ('프로젝트', 2027, 2);


-- ============================================================
-- 2. Employee
-- ============================================================

-- 20240001: active developer / management / PM candidate
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20240001', 'kimminjun@prampt.co.kr', '$2a$10$fgQ5z5iw5N7/WF5O7tmPqOi1AI3j8L7y..WO/3l3XQOXuySPc/Spm', '김민준',
    'ULsw2o8VflcD7p8g7eZoxMmtWLiApRZ6Q+4H5s84lxton8g/SeLoueM=', 'ac10b415496f84e01a1c7573f895d21a073fdbc8973f6ea19231524b54a38e74',
    '학사', DATE '2024-01-15', '개발',
    '경영진', '고급', '재직'
);

-- 20240002: active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20240002', 'parksoyeon@prampt.co.kr', '$2a$10$7Ru1ZUV4vMT4YBCa4GPgRuk35u1QTGd55cdo16fVTc/EgZyGobI8m', '박소연',
    'wRnQPXX00TKiqAs3mdFaNDlY+NaFe9ay1jotfodad+n8JDJ2NIIceVE=', 'cd6545acbc81c60b5514bcd3cda2692f28a7f30ea8724dc78346cbd82841528c',
    '석사', DATE '2024-03-04', '개발',
    '일반직원', '고급', '재직'
);

-- 20250001: active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20250001', 'leejisoo@prampt.co.kr', '$2a$10$coyaz68ARGIAhh.GtgvNQuDsCGbxFT8xfiTirKF70w9xNywCAeHQW', '이지수',
    '8mgaaY3kgUS6XC17seO7OBvv+m8FiKdO4mnAqdf8jm7Ulqe4hPfg5+c=', '1d8670c8f19e97175c61c2bbf98040d05027714abb851037b60facd21e30220e',
    '학사', DATE '2025-02-10', '개발',
    '일반직원', '중급', '재직'
);

-- 20250002: management employee
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20250002', 'choijunho@prampt.co.kr', '$2a$10$vOCI0RVQc4/fexBZq5jdbOxdZioWkw5HM43ZBGHo9Ap4APoeEvpd2', '최준호',
    'gcSZTgTYEkmq0+ERYSLrRBEeVEcRuUQIrQ8EghAstHLR1hu9dCcyDxc=', '73fd3cd05376102f966c25fea302c00adbbf42187db1a7c8120d2fac4c1bff62',
    '학사', DATE '2025-01-02', '경영관리',
    '경영진', NULL, '재직'
);

-- 20260001: junior active developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260001', 'jungyuna@prampt.co.kr', '$2a$10$PvejngtDZTF5IYEbFejAu.Rv/nfpc1QBXhU5sovMH3i/kUuCdeliS', '정유나',
    'oAzmwwdiEG3JQ+qA2sOG+7+olBI4JeEUQbxl3qUx8Uo775s05APhyb4=', 'c0de4c408b1577410407218e5d19ad3e1a44954b942d57d4c0628604540e586d',
    '전문학사', DATE '2026-01-05', '개발',
    '일반직원', '초급', '재직'
);

-- 20260002: retired developer
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260002', 'kanghyunwoo@prampt.co.kr', '$2a$10$T64P7asjD9KUf1S6NXcCv.8MdSDLMxE4MShq/JLR5whnzhL36G5/W', '강현우',
    'XNT2S8oppCyQ0H1FFFQpGk2iUqKkyfyRdtaB4cskMB0izFjasRyDC04=', '80d561504851af36b402f29963977e6d07a7b3c32a2e015f412d7ad36ed478ba',
    '학사', DATE '2026-02-01', '개발',
    '일반직원', '중급', '퇴직'
);

-- 20260003: marketing employee (not assignable as developer)
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260003', 'hanseojun@prampt.co.kr', '$2a$10$Cd4WUaLAgUg2GJHFIOXZ/ustAEVMSqgdq2bJLcSc1l9esXhGjog1i', '한서준',
    'wrOs0ECAVGqs3+4wL9bh3N2PcL6W853AT3HKlkCuNEc9uTSe6sh/hAk=', 'ebb9052dae63a675a9d7c38b644471eb760317aa507b042852c150f88a62cb2a',
    '학사', DATE '2026-03-02', '마케팅',
    '일반직원', NULL, '재직'
);

-- 20260004: R&D employee
INSERT INTO Employee (
    EmployeeID, LoginID, Password, EmployeeName,
    RRN_Encrypted, RRN_Hash,
    FinalEducation, HireDate, JobGroup,
    AuthLevel, TechGrade, EmploymentStatus
)
VALUES (
    '20260004', 'limjiwoo@prampt.co.kr', '$2a$10$uD2C908iTqaiZ60QE1Suf.vE1UWkA5KV.UJMpKR8wqxeF1FPEkqrS', '임지우',
    'w54AIhImPvQeM9bQPup40KJtQk4i+1EPVd1Em+Pqw8Af2Ma7S3fHDJ8=', '5890cba22e79e743d9a89b2ce6c16f06aec0c9c47164caa5899cf33f700a9b6f',
    '박사', DATE '2026-04-01', '연구개발',
    '일반직원', '고급', '재직'
);

-- ============================================================
-- 시연용 직원 22명 추가 (기존 8명 포함 총 30명)
-- 개발 직군 19명, 마케팅 1명, 경영관리 1명, 연구개발 1명
-- 추가 퇴직자 1명 및 기술등급 미지정 직원 포함
-- 비밀번호와 주민번호 관련 값은 SeedCryptoTool로 생성
-- ============================================================

INSERT INTO Employee (
    EmployeeID,
    LoginID,
    Password,
    EmployeeName,
    RRN_Encrypted,
    RRN_Hash,
    FinalEducation,
    HireDate,
    JobGroup,
    AuthLevel,
    TechGrade,
    EmploymentStatus
)
SELECT
    s.EmployeeID,
    s.LoginID,
    CASE s.EmployeeID
        WHEN '20260005' THEN '$2a$10$MqQNiQWMtH5G.xVarm2A..MjN7s2L/qMJ/kWoJ9Z7s064BMZYHgzq'
        WHEN '20260006' THEN '$2a$10$7mx81s5H3clX3Wfp/c2NzOkXbn6u6Ohby3eR0DYXcpPe1nwH7VIZq'
        WHEN '20260007' THEN '$2a$10$6tS6ord.asc81hAMVEAOT.MpbvUxyAb/Y8QFZWRDKTW6MLq7YaK.m'
        WHEN '20260008' THEN '$2a$10$nGfSWiOoo9TpHKJ9UlaQE.3huUMfP1ihj8.ur2fXJp3KV2i9dWo9G'
        WHEN '20260009' THEN '$2a$10$VAtBMePDok2eJX93TW8XuO9.TrxfGoDjQsiLi4jMnr/lLcGo6M26G'
        WHEN '20260010' THEN '$2a$10$kMevJcVzriEusrd8KVIQ3uLS6pxGK5l6lf3lcXtjHMkZSC0o/L8q6'
        WHEN '20260011' THEN '$2a$10$uT.xHQDrwF3l98VFBZrkWO1BbbU.a.j71W.dJEr.Go8/Oi0I3XB1O'
        WHEN '20260012' THEN '$2a$10$BctFMHZEoGuRam1IoDf4nOPZlfDbvJYWJzITAPvnGWC4of06tFnIy'
        WHEN '20260013' THEN '$2a$10$3Kvs0iyIqBOnjv5cyAKNQOPA3oc1tjpx1JXw0xZHcYAoVSGET8sFi'
        WHEN '20260014' THEN '$2a$10$3V9/UdSkDEqxyRByiKucZOnIdZJpRpRPbhE18CCrExlo3FtfkPMW.'
        WHEN '20260015' THEN '$2a$10$hl.phJ002B60XePVRsniROjifjm.mrYOwW2Zo6SQAhhpuqB0kvCgW'
        WHEN '20260016' THEN '$2a$10$USNrSp1d3eQ2vZCZA4m9GOTwWwQCoMdc/VpkAys9XIW5oB6QOKGkq'
        WHEN '20260017' THEN '$2a$10$GIxN8l5PoYuU7LxQlx6rp.WbfQpjTjd1CWSXrqJ1UPyj7jT6oV1Cy'
        WHEN '20260018' THEN '$2a$10$Q9JbkvQSK3s4p9Ic4jfFn.38YVWTFyc.ezsx5l8KFAEFe/TkGh.r2'
        WHEN '20260019' THEN '$2a$10$C/z7Zg5/y0wa5d66XRelB.ZV4BBdc5xUqnYUObnIEUKjwLVasLRMy'
        WHEN '20260020' THEN '$2a$10$FeoPc0UZS2kVj3nDSwAQRO.A1AE1JSMiKEaGNEDQTmKVZrvd1WfY2'
        WHEN '20260021' THEN '$2a$10$a5F4nK8cJkrS9wwpBztRsui9AAsYjSjk6KHYxuqb8/HPyUaVQeije'
        WHEN '20260022' THEN '$2a$10$LecoChYqeTW/6cL3YFOHQ.sGzTXXD0.fSTc.8kMfgg9AEhtvT5/b6'
        WHEN '20260023' THEN '$2a$10$iZYesLEtEA7jQTfQjczA4uaWkvzNAVa3fqoBHvA2VHvozyAeh6fMO'
        WHEN '20260024' THEN '$2a$10$GIkA.bOCXwYUAdJ.n66d4OEDOulfJLW7A3tnb8Q12xnHWTt4DA3H2'
        WHEN '20260025' THEN '$2a$10$Vk29RWgSdQlzYJyJMToByuNRwupN7uq1KY/.HoVCNz4bp0NxyZpHa'
        WHEN '20260026' THEN '$2a$10$nourB4RyFmFFOwzLp3M9HuwxWPuLIWpogdlS1VMWQIW0b5SxkMAmS'
    END,
    s.EmployeeName,
    CASE s.EmployeeID
        WHEN '20260005' THEN 'm4jPC6u1DRQ3BfTuqepnaAdbJ5Vcyq4+OgINC4yy8LU5+x4sKuquAEc='
        WHEN '20260006' THEN 'W5Sx/W3fGFnzhke8sq0t/9C+Nc1BL+n2HtL7/3mFys6V5aLySZYHwxo='
        WHEN '20260007' THEN 'yIwk77eT7UkqyN0ATPQFOoV/dqmTBUeHQtolj1HE32b2lf8P7TkrmzU='
        WHEN '20260008' THEN 'a5Q2q2YEAV2ZrIBqg2rpu66IdDHcCgPIN3Jp6BM6KC7nP7ldIGx2i6g='
        WHEN '20260009' THEN 'PbqD/Rjk1TspA27jYVOP2C286ylDtXRX3X5X9Ia7AICh2CxZYcExyHk='
        WHEN '20260010' THEN 'UsiOHGUabNIQeHuDbejhCu4ycUthLDyi/jh/gV20OwOe/6NarwqOq14='
        WHEN '20260011' THEN 'At5tePqDVznGXu3mhndix+JCLalxy6sznI6V9/q/ZhcsG0eb011ja1M='
        WHEN '20260012' THEN '2FJZPjKGFnGaI5xTsT4/SDLM3VPSE7KHklXcip/fcZCo3M38J1OZM/E='
        WHEN '20260013' THEN 'LxsP5i5oLueAOxdk+lMmt4HCjiyYSMpmhIlsbePGGWKYxi5YZw4IzMQ='
        WHEN '20260014' THEN 'ivKdIF4D8TpSEskLUw4J6QHm95O9Lbeg/UyIVhSH9p/KXS+wUHzM3bs='
        WHEN '20260015' THEN 'O+HpznKcXa/ZSRJtzhnnsy4UHBX79PFGCKVeJW5FDzZXKhgi5VVBsUQ='
        WHEN '20260016' THEN 'bNYmgYXZxTXyx34bnZLdcW4keAJT9MEbnCTuBFB8OmND4hE9e/8h138='
        WHEN '20260017' THEN '2sir1F9e4pHN3ZcJgH/Zd4g3gNwvqBfj2ctyQX3E6++KQnmQlMwnoZg='
        WHEN '20260018' THEN 'awAjy9m48x8FUfIaEmifDaYB7JxIQ0NqEqF7jiI6OiQwRhhOYvuwKHA='
        WHEN '20260019' THEN 'xbkOqlajxicUveM17eYyQf8yvHmUMi2ezvNqSrtaJJ1t10rDO046yJY='
        WHEN '20260020' THEN '4pBFXyvme08vmvji0zz39GAmosnSKj3oI1f4o1M1idd6PvKZ9yFkVow='
        WHEN '20260021' THEN 'NP58FPjG9p8+/APqNT9RMbAPn0E3iSU45Ksr9t0ReN3RosJfpkITlZQ='
        WHEN '20260022' THEN 'SYDwtWnLUoXQGQ1BMG3Yfxi9fT6BRnvmwFw2cAXjRRqyunEoSxAiiHU='
        WHEN '20260023' THEN '/JtM8oXoNX13rJ/29+nL3i115rBAObFGDrxh1jCkf08iYp5feb7lLqM='
        WHEN '20260024' THEN 'Vv+nPkOYaUFcVrL17lga79vbCl4x4q9Iho8WbFGcMJrS9ucKkzT3ayw='
        WHEN '20260025' THEN 'gvtSo7wK4lCiIL8i45rY2hOd58NoXzLynZJcsfk1Gf96MEVlNlN+TiI='
        WHEN '20260026' THEN 'URObYLA2saW0g4OVIwcZBjyhHvuQASB9xnQahqdNbct5qWZalglEqx4='
    END,
    CASE s.EmployeeID
        WHEN '20260005' THEN '47142fe36ec83dc148255e5f8683051daaa66be189d73ee030b55f77537a8a80'
        WHEN '20260006' THEN 'b45ed1963de1649038da53e455693fd007aeeab0f917525f3de7fe0a31b1a440'
        WHEN '20260007' THEN '060ea7e531df2f2eca0c15248324161b06460af24a1db3031b1763b477d480a4'
        WHEN '20260008' THEN '65baa251097efdcc51c7ca4626304f503bf4b30decbe4a6a9c3fcf1c05a9a0e2'
        WHEN '20260009' THEN '9705de4f0787e257556a32948f6c5fb58dbda58c04fc240cf5384f5fae90c385'
        WHEN '20260010' THEN 'd21ca8ee87595eb161fd0c33382e99ab6f5cdffcca807c84d406f088dff93411'
        WHEN '20260011' THEN '766569f37b75449406f63dbc228ea9c7842931f84bdc6d9f0d392e9012672c02'
        WHEN '20260012' THEN 'd84233819e1baa7944fd296e84e9dafc12a667b3061e0fa7dc73a8ca71fe47f3'
        WHEN '20260013' THEN 'ce88ecbbaba8b6053d4df7e4701e6f0dc87d0556e778f1d5816cfc9905cabb43'
        WHEN '20260014' THEN '717e1dd927a614398d5ab66bf7e2f112220491fb68b0a1c5208aa17a54de779b'
        WHEN '20260015' THEN '28c3b2476ac1a2be553d7f0ef102cd19ac5414bfb8b2050f47d5275c27fe09ca'
        WHEN '20260016' THEN '0a0c6671b0d79152a68e73c24315a5a9f48b197a829cee147930c8eaa64b278e'
        WHEN '20260017' THEN 'aa3b7a9e81153d1196b223a6710e159bdc4a4cf4782bc21270703de32eb3525e'
        WHEN '20260018' THEN '93693b4702e0b4a192296887331b3e12669016935e6ab9255c456fe908c50623'
        WHEN '20260019' THEN '2c6b41b55a1f4d1b947d3dcc19e0af6e0f720570e9cb932c6e1ede67d933a00f'
        WHEN '20260020' THEN '5a613dd97971f7a6950d93111999792086cfc821000caabb41cbe2a2e58aed3c'
        WHEN '20260021' THEN '04912ebbc29dd8ec3d5f746db7d6812e9ba805e7240a1c006a983064496d5e95'
        WHEN '20260022' THEN '87cbd5847b836cb7e769ff1c7c8dd00a2c8f879e29d148e9c693dd8e21521314'
        WHEN '20260023' THEN 'd1566e35277aa1a9b341eb4eeabf2ef4287bf0be35c0271045f1afccdecf7f11'
        WHEN '20260024' THEN '573c2794bd246365a28783669a12d30ea4b5a16b2a6e24ad88991f5a07b2d6b5'
        WHEN '20260025' THEN '380fda64fe5107d0c400eb9b5884d5502fdca8cd96ff668ff9a4d10eeb286324'
        WHEN '20260026' THEN 'bdc8ea05cfa91f52c21f32ec3ec73a7ebe746960ae5a40f930946d15a4297f16'
    END,
    '학사',
    DATE '2026-01-05',
    s.JobGroup,
    '일반직원',
    s.TechGrade,
    s.EmploymentStatus
FROM (
    SELECT
        '20260005' AS EmployeeID,
        'kimdohyun@prampt.co.kr' AS LoginID,
        '김도현' AS EmployeeName,
        '개발' AS JobGroup,
        '특급' AS TechGrade,
        '재직' AS EmploymentStatus
    FROM dual

    UNION ALL
    SELECT '20260006', 'leeseojun@prampt.co.kr',
           '이서준', '개발', '고급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260007', 'parkjiho@prampt.co.kr',
           '박지호', '개발', '고급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260008', 'choiyujin@prampt.co.kr',
           '최유진', '개발', '고급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260009', 'jungminseo@prampt.co.kr',
           '정민서', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260010', 'kanghajun@prampt.co.kr',
           '강하준', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260011', 'yoonseoah@prampt.co.kr',
           '윤서아', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260012', 'jangjunseo@prampt.co.kr',
           '장준서', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260013', 'limhayoon@prampt.co.kr',
           '임하윤', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260014', 'ohyunwoo@prampt.co.kr',
           '오윤우', '개발', '중급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260015', 'hansua@prampt.co.kr',
           '한수아', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260016', 'seojunho@prampt.co.kr',
           '서준호', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260017', 'shinyerin@prampt.co.kr',
           '신예린', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260018', 'kwonjaehyun@prampt.co.kr',
           '권재현', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260019', 'hwangchaeun@prampt.co.kr',
           '황채은', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260020', 'songminjae@prampt.co.kr',
           '송민재', '개발', '초급', '재직'
    FROM dual

    UNION ALL
    SELECT '20260021', 'baesubin@prampt.co.kr',
           '배수빈', '개발', NULL, '재직'
    FROM dual

    UNION ALL
    SELECT '20260022', 'hongjihun@prampt.co.kr',
           '홍지훈', '개발', NULL, '재직'
    FROM dual

    UNION ALL
    SELECT '20260023', 'moonhyunseo@prampt.co.kr',
           '문현서', '개발', '중급', '퇴직'
    FROM dual

    UNION ALL
    SELECT '20260024', 'yangnayeon@prampt.co.kr',
           '양나연', '마케팅', NULL, '재직'
    FROM dual

    UNION ALL
    SELECT '20260025', 'sonwoojin@prampt.co.kr',
           '손우진', '경영관리', NULL, '재직'
    FROM dual

    UNION ALL
    SELECT '20260026', 'jeoneunseo@prampt.co.kr',
           '전은서', '연구개발', NULL, '재직'
    FROM dual
) s;

-- ============================================================
-- 3. Skill
-- ============================================================

INSERT INTO Skill (SkillName, Category) VALUES ('Java',       '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Python',     '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('JavaScript', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Spring',     '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('React',      '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Oracle',     'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('PostgreSQL', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('Git',        '도구');

-- 시연용 기술 추가: 기존 8개 포함 총 15개
INSERT INTO Skill (SkillName, Category)
VALUES ('Go', '언어');

INSERT INTO Skill (SkillName, Category)
VALUES ('Kotlin', '언어');

INSERT INTO Skill (SkillName, Category)
VALUES ('Vue.js', '프레임워크');

INSERT INTO Skill (SkillName, Category)
VALUES ('Django', '프레임워크');

INSERT INTO Skill (SkillName, Category)
VALUES ('MySQL', 'DBMS');

INSERT INTO Skill (SkillName, Category)
VALUES ('Docker', '도구');

INSERT INTO Skill (SkillName, Category)
VALUES ('데이터 모델링', '기타');


-- ============================================================
-- 4. Customer
-- ============================================================

INSERT INTO Customer (CustomerName)
VALUES ('한빛금융');

INSERT INTO Customer (CustomerName)
VALUES ('새롬물류');

INSERT INTO Customer (CustomerName)
VALUES ('미래공공기관');

-- 시연용 고객사 추가: 기존 3개 포함 총 5개
INSERT INTO Customer (CustomerName)
VALUES ('다온커머스');

INSERT INTO Customer (CustomerName)
VALUES ('누리헬스케어');

-- ============================================================
-- 5. Career
-- External career only; every EndDate is before Employee.HireDate
-- ============================================================

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20240001', 'ABC테크',
    DATE '2020-01-02', DATE '2023-12-29',
    '백엔드 개발자', 'Java/Spring 기반 업무 시스템 개발'
);

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20240002', '데이터랩',
    DATE '2021-03-01', DATE '2024-02-20',
    '데이터 엔지니어', '데이터 처리 및 Oracle 기반 프로젝트 수행'
);

INSERT INTO Career (
    EmployeeID, CompanyName, StartDate, EndDate,
    RoleDescription, WorkDescription
)
VALUES (
    '20250001', '웹솔루션',
    DATE '2023-01-02', DATE '2024-12-31',
    '웹 개발자', 'React 및 Java 기반 웹 서비스 개발'
);


-- ============================================================
-- 6. EmployeeSkill
-- SkillID is looked up by SkillName so identity values are not hard-coded.
-- ============================================================

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Java';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Spring';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Oracle';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Git';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'Python';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'Oracle';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20240002', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'Java';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'React';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20250001', SkillID FROM Skill WHERE SkillName = 'JavaScript';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20260001', SkillID FROM Skill WHERE SkillName = 'React';

INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT '20260001', SkillID FROM Skill WHERE SkillName = 'Git';

-- 신규 개발 직원의 보유 기술 등록
-- 20260021, 20260022는 기술 미등록 조회 사례로 유지
INSERT INTO EmployeeSkill (EmployeeID, SkillID)
SELECT e.EmployeeID, s.SkillID
FROM Employee e
CROSS JOIN Skill s
WHERE
    (
        e.EmployeeID BETWEEN '20260005' AND '20260010'
        AND s.SkillName IN ('Java', 'Spring', 'Oracle', 'Git', 'Docker')
    )
    OR
    (
        e.EmployeeID BETWEEN '20260011' AND '20260015'
        AND s.SkillName IN ('JavaScript', 'React', 'Vue.js', 'Git')
    )
    OR
    (
        e.EmployeeID BETWEEN '20260016' AND '20260020'
        AND s.SkillName IN ('Python', 'Django', 'PostgreSQL', 'Git')
    );


-- ============================================================
-- 7. CustomerContact
-- ============================================================

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '김영희', '02-1000-1001 / younghee@hanbit.test'
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '오세훈', '02-2000-2001 / sehun@saerom.test'
FROM Customer
WHERE CustomerName = '새롬물류';

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '박은지', '02-3000-3001 / eunji@mirae.test'
FROM Customer
WHERE CustomerName = '미래공공기관';

-- 신규 고객사별 담당자 등록
INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '이수현', 'suhyun@daon.test'
FROM Customer
WHERE CustomerName = '다온커머스';

INSERT INTO CustomerContact (
    CustomerID, ContactName, ContactInfo
)
SELECT CustomerID, '정지민', 'jimin@nuri.test'
FROM Customer
WHERE CustomerName = '누리헬스케어';


-- ============================================================
-- 8. Project
-- 상태 기준일: 2026-11-05 / 2026-12-10
--
-- P2025001: 종료 (과거 이력)
-- P2026001: 수행 중
-- P2026002: 종료 (기존 평가 데이터 있음)
-- P2026003: 중단
-- P2026004: 수행 중
-- P2026005: 수행 중
-- P2026006: 수행 중
-- P2026007: 수행 중
-- P2026008: 종료 (고객·PM·동료 평가 데이터 있음)
-- P2026009: 종료 (평가 미등록)
-- P2027001: 착수 전
-- P2027002: 착수 전
-- ============================================================

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2025001', '금융 업무 고도화 프로젝트', CustomerID,
    DATE '2025-09-01', DATE '2025-12-20', NULL
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026001', '물류 통합 관리 시스템', CustomerID,
    DATE '2026-07-01', DATE '2026-12-31', NULL
FROM Customer
WHERE CustomerName = '새롬물류';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026002', '금융 고객 포털 구축', CustomerID,
    DATE '2026-02-01', DATE '2026-06-30', NULL
FROM Customer
WHERE CustomerName = '한빛금융';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026003', '공공 데이터 플랫폼 구축', CustomerID,
    DATE '2026-03-01', DATE '2026-12-31', DATE '2026-05-15'
FROM Customer
WHERE CustomerName = '미래공공기관';

INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026004', '차세대 물류 모바일 시스템', CustomerID,
    DATE '2026-11-01', DATE '2027-03-31', NULL
FROM Customer
WHERE CustomerName = '새롬물류';

-- ============================================================
-- 시연용 프로젝트 추가: 기존 5개 포함 총 12개
-- 중간발표(2026-11-05)와 최종발표(2026-12-10)의 상태 유지
-- ============================================================

-- 수행 중: 커머스 주문 관리
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026005', '커머스 주문 관리 시스템', CustomerID,
    DATE '2026-08-01', DATE '2027-02-28', NULL
FROM Customer
WHERE CustomerName = '다온커머스';

-- 수행 중: 의료 예약 관리
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026006', '의료 예약 관리 시스템', CustomerID,
    DATE '2026-09-01', DATE '2027-03-31', NULL
FROM Customer
WHERE CustomerName = '누리헬스케어';

-- 수행 중: 공공 데이터 통합
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026007', '공공 데이터 통합 서비스', CustomerID,
    DATE '2026-10-01', DATE '2027-04-30', NULL
FROM Customer
WHERE CustomerName = '미래공공기관';

-- 종료: 고객·PM·동료 평가 데이터가 있는 프로젝트
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026008', '커머스 고객 분석 시스템', CustomerID,
    DATE '2026-02-01', DATE '2026-08-31', NULL
FROM Customer
WHERE CustomerName = '다온커머스';

-- 종료: 평가 미등록 상태를 보여 줄 프로젝트
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2026009', '의료 고객 지원 시스템', CustomerID,
    DATE '2026-03-01', DATE '2026-09-30', NULL
FROM Customer
WHERE CustomerName = '누리헬스케어';

-- 착수 전: 2027년 금융 프로젝트
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2027001', '금융 모바일 서비스 고도화', CustomerID,
    DATE '2027-01-11', DATE '2027-06-30', NULL
FROM Customer
WHERE CustomerName = '한빛금융';

-- 착수 전: 2027년 물류 프로젝트
INSERT INTO Project (
    ProjectID, ProjectName, CustomerID,
    StartDate, EndDate, SuspendDate
)
SELECT
    'P2027002', '물류 배송 추적 플랫폼', CustomerID,
    DATE '2027-02-01', DATE '2027-08-31', NULL
FROM Customer
WHERE CustomerName = '새롬물류';

-- ============================================================
-- 9. Participation
-- ============================================================

-- Past project P2025001
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2025001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2025001');

-- Active project P2026001
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260001', 'P2026001');

-- Completed project P2026002
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240001', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260001', 'P2026002');

-- Suspended project P2026003
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20240002', 'P2026003');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2026003');


-- 시연용 참여 및 투입 데이터 보강
INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20250001', 'P2025001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260005', 'P2026003');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260006', 'P2026004');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260007', 'P2026004');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260008', 'P2026004');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260009', 'P2026004');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260005', 'P2026005');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260010', 'P2026005');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260011', 'P2026005');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260012', 'P2026005');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260006', 'P2026006');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260013', 'P2026006');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260014', 'P2026006');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260015', 'P2026006');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260007', 'P2026007');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260016', 'P2026007');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260017', 'P2026007');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260020', 'P2026007');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260005', 'P2026008');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260010', 'P2026008');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260011', 'P2026008');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260012', 'P2026008');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260006', 'P2026009');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260013', 'P2026009');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260014', 'P2026009');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260015', 'P2026009');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260005', 'P2027001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260018', 'P2027001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260021', 'P2027001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260022', 'P2027001');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260007', 'P2027002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260019', 'P2027002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260016', 'P2027002');

INSERT INTO Participation (EmployeeID, ProjectID)
VALUES ('20260020', 'P2027002');


-- ============================================================
-- 10. Assignment
-- ============================================================

-- P2025001
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2025001', 'PM',
    DATE '2025-09-01', DATE '2025-12-20'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2025001', '프로그래머',
    DATE '2025-09-01', DATE '2025-12-20'
);

-- P2026001 - active
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2026001', 'PM',
    DATE '2026-07-01', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026001', 'PL',
    DATE '2026-07-01', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026001', '프로그래머',
    DATE '2026-07-15', DATE '2026-12-31'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20260001', 'P2026001', '테스터',
    DATE '2026-08-01', DATE '2026-12-31'
);

-- P2026002 - completed
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240001', 'P2026002', 'PM',
    DATE '2026-02-01', DATE '2026-06-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026002', '분석가',
    DATE '2026-02-01', DATE '2026-04-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026002', '프로그래머',
    DATE '2026-02-10', DATE '2026-06-30'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20260001', 'P2026002', '테스터',
    DATE '2026-03-01', DATE '2026-06-30'
);

-- P2026003 - suspended
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026003', 'PM',
    DATE '2026-03-01', DATE '2026-05-15'
);

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20250001', 'P2026003', '프로그래머',
    DATE '2026-03-10', DATE '2026-05-15'
);


-- 시연용 투입 데이터 추가
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20250001', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2025001';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260005', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026003';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260006', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026004';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260007', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026004';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260008', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026004';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260009', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026004';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260005', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026005';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260010', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026005';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260011', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026005';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260012', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026005';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260006', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026006';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260013', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026006';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260014', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026006';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260015', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026006';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260007', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026007';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260016', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026007';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260017', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026007';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260020', p.ProjectID, '테스터',
       DATE '2026-12-15', NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026007';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260005', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026008';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260010', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026008';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260011', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026008';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260012', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026008';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260006', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026009';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260013', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026009';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260014', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026009';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260015', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2026009';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260005', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027001';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260018', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027001';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260021', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027001';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260022', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027001';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260007', p.ProjectID, 'PM',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027002';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260019', p.ProjectID, 'PL',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027002';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260016', p.ProjectID, '프로그래머',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027002';

INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
SELECT '20260020', p.ProjectID, '테스터',
       p.StartDate, NVL(p.SuspendDate, p.EndDate)
FROM Project p
WHERE p.ProjectID = 'P2027002';

-- 동일 프로젝트에서 두 직무를 수행하는 사례
INSERT INTO Assignment (
    EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate
)
VALUES (
    '20240002', 'P2026001', '설계자',
    DATE '2026-09-01', DATE '2026-09-30'
);


-- ============================================================
-- 11. Evaluation
-- Use completed project P2026002
-- ============================================================

-- Customer evaluation: customer contact evaluates employee;
-- PM 20240001 enters the evaluation on behalf of the customer.
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
SELECT
    'P2026002',
    '고객',
    '20250001',
    NULL,
    cc.ContactID,
    '20240001',
    5,
    '업무 이해도가 높고 결과물의 품질이 우수함',
    4,
    '고객 요청에 대한 응답과 협업이 원활함',
    DATE '2026-07-10'
FROM CustomerContact cc
JOIN Customer c
  ON c.CustomerID = cc.CustomerID
WHERE c.CustomerName = '한빛금융'
  AND cc.ContactName = '김영희';

-- PM evaluation
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    'PM',
    '20250001',
    '20240001',
    NULL,
    NULL,
    4,
    '담당 개발 업무를 일정에 맞추어 안정적으로 수행함',
    4,
    '팀 내 의사소통이 원활하고 협업 태도가 좋음',
    DATE '2026-07-11'
);

-- Peer evaluation
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    '동료',
    '20250001',
    '20240002',
    NULL,
    NULL,
    4,
    '개발 과정에서 맡은 업무를 성실하게 수행함',
    5,
    '문제 발생 시 적극적으로 공유하고 협력함',
    DATE '2026-07-12'
);

-- Additional PM evaluation for tester
INSERT INTO Evaluation (
    ProjectID,
    EvaluationType,
    EvaluateeEmployeeID,
    EvaluatorEmployeeID,
    EvaluatorContactID,
    InputByEmployeeID,
    WorkScore,
    WorkComment,
    CommScore,
    CommComment,
    EvaluationDate
)
VALUES (
    'P2026002',
    'PM',
    '20260001',
    '20240001',
    NULL,
    NULL,
    4,
    '테스트 케이스 작성과 결함 확인을 충실히 수행함',
    4,
    '개발자와의 결함 공유가 원활함',
    DATE '2026-07-11'
);

-- ============================================================
-- P2026008 평가 데이터
-- 평가 대상: 20260011 (윤서아)
-- 프로젝트 종료일: 2026-08-31
-- ============================================================

-- 고객 평가: 고객사 담당자의 평가를 PM이 대리 입력
INSERT INTO Evaluation (
    ProjectID, EvaluationType, EvaluateeEmployeeID,
    EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
    WorkScore, WorkComment, CommScore, CommComment,
    EvaluationDate
)
SELECT
    p.ProjectID, '고객', '20260011',
    NULL, cc.ContactID, '20260005',
    5, '고객 요구사항을 정확히 이해하고 분석 기능을 구현함',
    4, '요청사항과 진행 상황을 명확하게 공유함',
    DATE '2026-09-10'
FROM Project p
JOIN CustomerContact cc
    ON cc.CustomerID = p.CustomerID
WHERE p.ProjectID = 'P2026008'
  AND cc.ContactName = '이수현';

-- PM 평가
INSERT INTO Evaluation (
    ProjectID, EvaluationType, EvaluateeEmployeeID,
    EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
    WorkScore, WorkComment, CommScore, CommComment,
    EvaluationDate
)
VALUES (
    'P2026008', 'PM', '20260011',
    '20260005', NULL, NULL,
    4, '담당 기능을 일정에 맞추어 구현하고 오류를 수정함',
    5, '문제 상황을 신속하게 보고하고 팀과 협력함',
    DATE '2026-09-11'
);

-- 동료 평가
INSERT INTO Evaluation (
    ProjectID, EvaluationType, EvaluateeEmployeeID,
    EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID,
    WorkScore, WorkComment, CommScore, CommComment,
    EvaluationDate
)
VALUES (
    'P2026008', '동료', '20260011',
    '20260010', NULL, NULL,
    4, '코드 검토 의견을 반영하고 담당 업무를 성실하게 수행함',
    5, '기술적인 문제 해결과 지식 공유에 적극적으로 참여함',
    DATE '2026-09-12'
);

COMMIT;

PROMPT ============================================================
PROMPT 02_insert_data.sql completed successfully.
PROMPT ============================================================
