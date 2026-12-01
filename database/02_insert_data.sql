-- ============================================================
-- MJU Database Project
-- File: 02_insert_data.sql
-- DBMS: Oracle 12c+
-- Purpose: Insert initial/demo data
--
-- 이 파일은 database/seed/generate_extra.py (generate_seed.py 데이터 + 2025년 소규모 프로젝트) 로 생성했습니다. 직접 고치지 말고 생성기를 고친 뒤 다시 만드세요.
--
-- [가정] 프로젝트 가이드의 회사 규모를 그대로 따릅니다.
--   - ㈜프람트솔루션: 2011년 설립 SI 업체, 재직 100명 = 개발 70 + 마케팅 9 · 경영관리 13 · 연구개발 8
--     퇴직자 8명은 이력 보존을 위해 함께 적재 (재직 여부 = 퇴직, 로그인 불가)
--   - 개발자 70명이 월 평균 10개 안팎의 프로젝트를 동시에 수행
--     (구축 SI · 고도화 · 연간 운영·유지보수 SM · 정보화전략계획 ISP)
--   - 시스템 도입 시 2025-01-01 이후 종료된 프로젝트부터 이관 (DAR-019)
--     → 2024년 착수분은 원래 번호를 유지해 번호가 비어 있음 (P2024014, P2024016 ...)
--   - 데이터 기준일 2026-11-25, 최종 시연일 2026-12-10: 두 날짜 사이에는 착수·종료·투입 경계가 없음
--     (그 사이에 시작할 투입은 2026-11-23(월)로 당기고, 그날 다른 투입이 있으면 2026-12-14(월)로 미룸)
--   - 투입 시점은 직무별로 다름: 분석가·설계자는 초반, 프로그래머는 중반, 테스터는 후반, PM·PL은 전 기간
--   - 고객사·담당자·이전 직장은 모두 가상의 이름이며 실제 기관과 무관
--
-- Password / RRN_Encrypted / RRN_Hash는 SeedCryptoTool로 생성했습니다 (가상 주민번호).
-- 실행 시 백엔드와 같은 암호화 키를 사용해야 합니다.
-- 초기 비밀번호: 경영진 Manager123! / 그 외(인사관리 포함) Employee123!
-- ============================================================

-- 예상하지 못한 SQL 오류가 발생하면 실행을 중단합니다.
WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK

SET DEFINE OFF
SET SQLBLANKLINES ON
SET FEEDBACK OFF

-- ============================================================
-- 1. IdCounter — 연도별 마지막 프로젝트 번호·직원 번호
-- ============================================================

INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('프로젝트', 2024, 21);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('프로젝트', 2025, 26);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('프로젝트', 2026, 18);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('프로젝트', 2027, 3);

-- 직원번호 연도별 마지막 순번 (입사연도 기준). 인사가 직원을 등록하면 이 다음 번호를 발급
-- 이관 전 퇴사자 몫으로 비어 있는 번호는 다시 쓰지 않음
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2011, 3);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2012, 4);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2013, 6);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2014, 7);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2015, 8);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2016, 9);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2017, 11);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2018, 11);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2019, 15);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2020, 13);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2021, 17);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2022, 15);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2023, 13);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2024, 14);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2025, 15);
INSERT INTO IdCounter (CounterType, CounterYear, LastNo) VALUES ('직원', 2026, 10);

-- ============================================================
-- 2. Employee — 재직 100명 + 퇴직 8명
-- 직원번호 = 입사연도 + 연도별 순번 (이관 전에 퇴사한 직원 몫으로 번호가 빈 곳이 있음)
-- 기술등급은 경영진이 경력을 보고 부여 (대략 총 경력 4년 미만 초급 / 10년 미만 중급 / 19년 미만 고급 / 그 이상 특급, 석사 +2년·박사 +4년)
-- 2026-11-02 입사한 신입 2명은 아직 등급 미부여
-- 권한: 경영진(임원) / 인사관리(경영지원실 인사 담당) / 일반직원
-- 신입 정성우는 인사가 사번만 발급하고 아직 회원가입 전 (LoginID·Password NULL, 초대 코드 PRMT-7K2Q · 2026-12-31까지)
-- ============================================================

-- 이상훈 (경영관리 / 대표이사)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20110001', 'leesanghoon@prampt.co.kr', '$2a$10$GloPKmp2ZdTO8t8ruhCaMesj3WQar7qkOSxN7PHil5IZy8pzpYTBG', '이상훈', '0O8czAFQcuoavlWHCAdoSCTNFYOGW480z+A3YOJQdey/BWBKgVuASMs=', '4e82aaa92e09f171c05d136037f782b283ce799340311cccc9a805c2b9104a83', '석사', DATE '2011-03-02', '경영관리', '경영진', NULL, '재직');
-- 전종훈 (개발 / 사업본부장 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20110003', 'jeonjonghoon@prampt.co.kr', '$2a$10$Hy4zvmAoQQdVFq/qmfU.YuDqV4XzhPFJadGq/PjIvqcxTzKh.A3WS', '전종훈', 'MkqoXoAXOh2a01f0rUx1EJA6ZUGIGIvA8++2Q53qI7srGvHFDXNutfo=', '8ccec65f317e4af3d43c5ec4ee34c8c7ce252483d7ac608ff49a9523e3ac5a3b', '학사', DATE '2011-05-02', '개발', '경영진', '특급', '재직');
-- 박성진 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20120001', 'parksungjin@prampt.co.kr', '$2a$10$OmJjE4Cwm1Q.HyvfVq72suaNgqFYlAiKXe13SDAEhAo6P7N867um.', '박성진', 'J3J5UoCWZPNXB+b2li9FRoYfVEkcKE51BiHEy0GCjSI6BaaTGSesKOk=', '408d72a106581afc94c02cb352dd732d2788d3a2c233ef791613456ff02ea40f', '학사', DATE '2012-02-01', '개발', '일반직원', '특급', '재직');
-- 장성호 (연구개발 / 기술연구소장 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20120002', 'jangsungho@prampt.co.kr', '$2a$10$4a6l05lmfMHqP14Ao827.eN72hTQw0DEWpFx2HM2LRHCYoUSy586C', '장성호', 'ZkLvxp2UGYZwwUPuGBB3hPjlUQOtvC3G8KdQ6CIqiNiaF0Mo2JEZ/DQ=', '05c716c50404c78e6fefc2850948fa5acca275a2125bd055ea49bf71b6f1a449', '박사', DATE '2012-03-02', '연구개발', '경영진', '특급', '재직');
-- 최준호 (경영관리 / 경영지원실장)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20120004', 'choijunho@prampt.co.kr', '$2a$10$BSx1JzsZJre6/EouY/C1wudLpn8fkjZKgvV4CC1YRfrlQujvh9ASC', '최준호', 'CSEOIvqaU6PAAKKfOEWLJNhicknpcQJF4ARrQur9R2uH8htU9+8G8P8=', 'a23003e931395f4319c4eff90d30bddc7f73207902988d4ede15d7ad547ce9ca', '학사', DATE '2012-07-02', '경영관리', '경영진', NULL, '재직');
-- 우상진 (경영관리 / 퇴직 / 마지막 근무일 2025-03-31)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20130002', 'woosangjin@prampt.co.kr', '$2a$10$NAMOIxJWhJgyy3Df9aps4.3uHMxQKVFQJqbezOdtOE9rwwRUKmUN6', '우상진', '8IywOuYFAmBxKwMk24oFRlOhHulVtdazkWtMBIDSIM77kROjU0EKktc=', '23ee2d91c4ea545b6b27975c26409be13ff673cca51a6c17a8b31a2681817fd1', '학사', DATE '2013-01-02', '경영관리', '일반직원', NULL, '퇴직');
-- 이정훈 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20130003', 'leejunghoon@prampt.co.kr', '$2a$10$DiZQDy8iWxvvRWpu6sDF3e5AOh26tlZ7v8LBh9XBR1OdS0ckNq89.', '이정훈', '7+NTo2ni3HdqoWIhzGBa493B4uroWhwKJdTZpoRN+Dx1EfePaNWL3X8=', 'e8d24d321724014a7fa29cef62a8c5ed67279c7614045de474fa17921fbc07ab', '학사', DATE '2013-04-01', '개발', '일반직원', '특급', '재직');
-- 정미경 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20130005', 'jungmikyung@prampt.co.kr', '$2a$10$KktdanlFENzMbvlnTkMyketiVjYaV22Y0blHc743d2X5e4HSxHVqW', '정미경', 'IGmj1/GHYYAu0ntxunvhWKLzefhTOyo3IagTGktteLJJZCnRah1YO9A=', 'cc765ed8e42505560cf8da135e0a10e1d05b69058b8f7e92b8dedab58c7892da', '학사', DATE '2013-05-06', '경영관리', '일반직원', NULL, '재직');
-- 권오현 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20130006', 'kwonohyun@prampt.co.kr', '$2a$10$v/PtGZe28vG5wgFwek41fubbRiayQA25wlGQHv9ObyrrGMatDtf/a', '권오현', 'WFfLOzUWnBCEetigA46PI0JFmk2KZZxL5IZ9V72tb5eequIkGbIXT54=', 'c6ff107016473d7fcd3f95e12ede352b446e8726e778bee11366c59646a90d77', '학사', DATE '2013-09-02', '마케팅', '일반직원', NULL, '재직');
-- 오세영 (경영관리 / 사업관리팀장)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20140002', 'ohseyoung@prampt.co.kr', '$2a$10$5hik3k6d2xD8/qHuNPy9Q.Pql6OwpAxCBUC0xWxQOS9mul9H48sRC', '오세영', 'WiZkQ0XuH2QrU2F+KtYaEvsJq00GEoWuKG7idZazugD8L7Uz6DueEJg=', 'f94ed7ca996bdd29645531b119464834746cf78f73b60fc82d6e7e4f1f584196', '학사', DATE '2014-03-03', '경영관리', '경영진', NULL, '재직');
-- 최선희 (마케팅 / 퇴직 / 마지막 근무일 2025-10-31)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20140003', 'choisunhee@prampt.co.kr', '$2a$10$XzlCB.vhNjZtjTsh4QRbwu3XnFsGxo1Ak6N8VrDGe/TUFyEwpaBXO', '최선희', 'CYdk+rGEMN+cUvAps7mAqtTLPixprqhslMdHYhQPFcqwx2Xvg9S7AgE=', 'f0d2fc58bd2c41da0f82cacde4c07560d6bd02b19100df03752733a0c2e55a4a', '학사', DATE '2014-03-03', '마케팅', '일반직원', NULL, '퇴직');
-- 최영미 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20140005', 'choiyoungmi@prampt.co.kr', '$2a$10$RNXuFNa7N.igbpKKqJzOdeCvQH/hOaT.cXictaybbByrCtCO9o6Eu', '최영미', 'iqs1S/zGfZa7xpfY5hkHC6u86JXGNT9ItI0KQRc0HA3Lvkec18hQtNc=', '77411c1327aff7d2b36f381fc718c857dd9ccd1e628f453040e05c05d8965a3b', '석사', DATE '2014-06-02', '개발', '일반직원', '특급', '재직');
-- 한동욱 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20140007', 'handongwook@prampt.co.kr', '$2a$10$OdoA/ddRgDb8ZauloK6Wd.9gv0jHy6Ztc2x/E6unoFv.LteZgy5Be', '한동욱', '5BDnEdLPpH+qpr5jyM2We15o6kzQ44cKtR6WMnU2iHeBHgUurq0/ZNQ=', '8e12af45b7684ff81040c57f688de14a71b5406d14852fa3e857fe75c79d4a3a', '학사', DATE '2014-09-01', '개발', '일반직원', '특급', '재직');
-- 정재원 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20150002', 'jungjaewon@prampt.co.kr', '$2a$10$4jMO/YparR8OkLpJ5EJ6sO7EGCcczzbZwmxGTN8cZQ4t9C00bV4HO', '정재원', '0nZlG2W8GiG0dkb27XdsdM24zKtNWoP8023X+Bk6u7k6YG1pTB2VTQI=', '434dbf5da61bd774e9c7aaca0de594f4b3218975e4b74d9cf716566169779e10', '학사', DATE '2015-01-05', '개발', '일반직원', '특급', '재직');
-- 박소연 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20150005', 'parksoyeon@prampt.co.kr', '$2a$10$GMdhbcohkf1o0rLfWFui8erkHejEnhnen0zNLrHvnhPhYVbUyYl0.', '박소연', 'BtHkXly31EBvCZvlmWYKpL887hWREz1ZkMWrxfcg2r33pWm0m5qPtW4=', '26f23eca67d4f40923375e6c03ef2951a6610cad706649a0ae3028dee3f246d2', '석사', DATE '2015-03-02', '개발', '일반직원', '고급', '재직');
-- 유경민 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20150007', 'yookyungmin@prampt.co.kr', '$2a$10$BmsOwgskxd/Ms41Sia1MtOjg95qjwxt.vmlJX/vyxucpCQVkVjGmC', '유경민', 'JnGqdnZRKEm3mSo0Z70/neq3lUvls3vip0aBZI5uXMqzJrwV3t6IlgM=', 'ea81fe5b722eb1540fc5c37f8078ff80bb73a516ac639956d4117c4757b4782f', '학사', DATE '2015-04-01', '마케팅', '일반직원', NULL, '재직');
-- 조성민 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20150008', 'chosungmin@prampt.co.kr', '$2a$10$6zddVpzTDoQjmEQYfCwtGO4HbdYLhKgeQ9Iz0Ghg1GbjX8FQyyGkW', '조성민', 'RNnaCOuTG4kLoJa3FdzKGcpJ5JuGwWBs/B8DI9vvZwfD/9ci0Q3g9gI=', 'e8f18e7896d0b4dc2bcc0e7205863d79b0fd1776e90c52bfc121627f1ca56c9f', '학사', DATE '2015-07-01', '개발', '일반직원', '고급', '재직');
-- 배성호 (개발 / 고급 / 퇴직 / 마지막 근무일 2025-12-31)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160001', 'baesungho@prampt.co.kr', '$2a$10$l3gOewDOrrq9.hW3SFZNzehikgZ.vbLPG1F8lYl74zibnlU0Hz9AS', '배성호', 'Vsc5NAAoAyLepRBA1N4zyzJG+XpiZGwQJMDrhREF7l+lQoGHMPmJkgI=', '9a502dd01f8800eb2ac4581180a1852221f84c3a2440d062aa1e9494e87cd586', '학사', DATE '2016-01-04', '개발', '일반직원', '고급', '퇴직');
-- 신혜원 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160003', 'shinhyewon@prampt.co.kr', '$2a$10$HQ0g5vftIGi8RmlIj/iisO6X2l4pczAMGIssA8DLOM7bA/vR3dQYm', '신혜원', 'lXjYFFY4bhhy9YxW5fwkeXiAts/vQ6K01/PZ2unF5yNAaKZnhlXeIiA=', '453f36e5ac9f94bd05cb3a5efcd204db409d0bfda3374cc580c5a50cc8ead5d3', '석사', DATE '2016-02-01', '개발', '일반직원', '고급', '재직');
-- 한상우 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160004', 'hansangwoo@prampt.co.kr', '$2a$10$V4MbHPk5P9c58rQ.EHrUXOACHOWMywXMGODH3Aja6/ELJ3dPt1Dby', '한상우', '2qyjnmPFQASDCQ6rM8jh3wSyEqhzUBR5XZLOr2pclSmWtmCXwyLjEF4=', '4f73748bf0576b5d0bcc32e7705c4a7b5d5efb601820596a4f8cc0129a87cd1c', '학사', DATE '2016-02-01', '경영관리', '인사관리', NULL, '재직');
-- 윤상철 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160005', 'yoonsangchul@prampt.co.kr', '$2a$10$ZkfdXq6Xo4qmt4iPEDDvY.QmCQ4gxMJQTZ7oY13rDS3qWG1IyiyOm', '윤상철', 'mqRhzr4QboYVG4C5CrjzSPZVXcTHa5Apc8rGFdUHhMJh43Wowl7DvEs=', 'c41b8ebb76f2f6d25ea29002df2eb7736c0dc236450b592a3466cc021e61d8be', '전문학사', DATE '2016-03-02', '개발', '일반직원', '특급', '재직');
-- 이승현 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160006', 'leeseunghyun@prampt.co.kr', '$2a$10$yFYJtAi27wnxvS..1nRhgO71ZmlyNChgDtBZ9TrhAhScY0Mq.LOCK', '이승현', 'PLGFSd3MqjR6FBvxxV5Uq/wRFueJElIbTJEckWe3ITiGJzSUcXbrti8=', '27095ba9f6bfa1d16d8070dc69c36e470c75a3835635bf911162c9a5b1a04b0d', '학사', DATE '2016-05-02', '개발', '일반직원', '고급', '재직');
-- 권민정 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160007', 'kwonminjung@prampt.co.kr', '$2a$10$xv7rYrtpfl9dqNKqwXTtP.YpRocIv2O9ysAu94974iwava2U7dY4q', '권민정', 'G0rdTW1wzJrt6caYJ9UD0+SHutzEhiugayuif0tO1TH2p8H36+0Gky4=', '870a3623aa776bfa345beb74bf2402f1cb488f01d11d68e69888a6a8c609b3c0', '학사', DATE '2016-07-01', '개발', '일반직원', '고급', '재직');
-- 고민석 (연구개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20160009', 'kominseok@prampt.co.kr', '$2a$10$zYkpKT3iDYLyKhkYCxVBtO5C.uAwRmZEPhnhseVc3N.QFlaxa8XO6', '고민석', 'cXXJ0V6yBNhZNeV3hUeOAQLQH6DSOFQ3nq6GLGfRK9YmiXEGjMI2uS0=', 'b20f8da7dbbc4b7229889a98716b9d16334f2aa0d73e9d0f2a8e025a999e7e0e', '석사', DATE '2016-08-01', '연구개발', '일반직원', '고급', '재직');
-- 홍지은 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170002', 'hongjieun@prampt.co.kr', '$2a$10$tjO4SY5yX5IqCXxuYw.v0O9/Ighlu89X2pH1Z/epamNZJkFrktri2', '홍지은', 'XgyGGVo1SIHWJhQ2JUSVi81zmKBb1tILg5le3tUfBQksSa0FNcI34SQ=', '6e0cea6ee37d77cabf845fcf10474117d750dc932f19af10e404f0d0961e02e4', '석사', DATE '2017-01-02', '개발', '일반직원', '고급', '재직');
-- 김현주 (개발 / 특급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170003', 'kimhyunjoo@prampt.co.kr', '$2a$10$c.qDSFrUEUjpizYb5XVT1ueeeJI3c1hH30bts3DQ.xzRoox1Qeuze', '김현주', '2S2x8OTcCnX/TBAq+E48nPrvbeEQ/7H4tS9U9dtuPWsjweUZ5P5GcrQ=', '9a1f224292ca37d1871a716b7c06078c7047d2a4596fd94b3bf9e36d0f01e085', '학사', DATE '2017-02-01', '개발', '일반직원', '특급', '재직');
-- 강현우 (개발 / 중급 / 퇴직 / 마지막 근무일 2026-06-30)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170004', 'kanghyunwoo@prampt.co.kr', '$2a$10$zgbP.Lxj3ATFl3aY5xTaIuJGjvWdIgg.G89oYI/ybbXmOfkjVA2Ze', '강현우', '1mjpCfsdrdyaOOj3+DBk5IcBhJ9CnKTs8F1eJpydQx0+rXOxY2EfKIU=', '64ba241ef16131034658296fe9f712172842250cceb45366bab0b62a121d60c7', '학사', DATE '2017-03-02', '개발', '일반직원', '중급', '퇴직');
-- 김지훈 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170005', 'kimjihoon@prampt.co.kr', '$2a$10$z/0AGReXI68DVVasImdWfeS4iiC9fXXE7mtm3Dk1najT95jPLJ40G', '김지훈', '6Txh0Bhh2PTS26mX1KnCsl1JP1DCJONed+PcWiH7yKFWfC0ujCcegBA=', '957bb6477bc02bd3f0a3c8b3d7c11224fff2eaa35c921749e473362e925d66fb', '학사', DATE '2017-03-02', '개발', '일반직원', '고급', '재직');
-- 류지현 (연구개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170007', 'ryujihyun@prampt.co.kr', '$2a$10$GmpX5fOCY8pb.gI2Cml6Xe1QTJMxMuHUi6vi/ReAScFGJvrDzJ0oa', '류지현', 'YfP6Lr6uj67eZoPnI8h0sfo+7lUomeOmfCZowrkw8LYAOYCJizeiitY=', '2020bcc01526455f180750e97e6487440d98e66da12cd42d274503ef064c8a34', '박사', DATE '2017-03-02', '연구개발', '일반직원', '고급', '재직');
-- 신동욱 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170008', 'shindongwook@prampt.co.kr', '$2a$10$ObWnetebBRTK.DgaQWnJou67KW3stva2IN4/cg3qNy3cHub9DvkwW', '신동욱', 'bFBSOJQevugY0d8YX9Z33CMwomzCTKIGMrObC+dTgargz9nFbo7eXRQ=', '92c11ed9b69fdc7b90f1e3bc8d2b25bca3a2b74df7eb080044bb705bf20dbaab', '학사', DATE '2017-03-02', '마케팅', '일반직원', NULL, '재직');
-- 강은정 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170009', 'kangeunjung@prampt.co.kr', '$2a$10$jgC2D3zup8M1VkXoLb8Jfes6HRSHk42VQklhbI4V8UcO9oa0Wp1mG', '강은정', 'iOrWyrN1Dq3o+941rKpnxe0302h2k1UNyiO9dBxQjq/YkhKf5zEBtiA=', 'c9e171af112f0fbd642e99fab9ca1ea6853c49dddaf8df51f25aaf6db51ceaf8', '학사', DATE '2017-04-03', '개발', '일반직원', '고급', '재직');
-- 오진우 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170010', 'ohjinwoo@prampt.co.kr', '$2a$10$pDT.4dxM1mDrzpXQuoMREOUAz1b7/5ZGZUQkc7O0sReVkmf3gzNMK', '오진우', '9GA8RfOmHN3scaKKrVLD+77e/7QgvJGO3NcgX1LBiv7sdBlE9INyF9U=', 'e5cab684c7089b96601fe0e8b2906e602d4e680e210b2ea9012073c98a125760', '학사', DATE '2017-08-01', '개발', '일반직원', '고급', '재직');
-- 윤혜진 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20170011', 'yoonhyejin@prampt.co.kr', '$2a$10$txcaYc.SybMMXIUmXHFfVuSoBfccfMRliVjjVwuSivC1qB3RHytUW', '윤혜진', 'asMDmxf7Hjz0a1vbVWq2yuTJAQGbQt4U+a8jqJHMHNGBogbD8dEE5hA=', 'be5c6ef2a76bbd23e8269bcadc1c85cc9aed2f6563eac2ea64f8ea92883fcdfe', '학사', DATE '2017-09-04', '경영관리', '일반직원', NULL, '재직');
-- 임재형 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180001', 'limjaehyung@prampt.co.kr', '$2a$10$JhziJ/Pq4D0V0NMAlXesDe4JdhE/8x/lXbyxWtkev.egiKasZJTuK', '임재형', 'MmTjezt8l/lJXKZ+YnuV0IWs1rs4s2Bv+mpbh/9FsdnL4GC58HBiigU=', 'c9e20f75d82be7797d2cf4870ecf01bf4a76c75d925f432693bf8f3a7f884154', '학사', DATE '2018-01-02', '개발', '일반직원', '고급', '재직');
-- 임동현 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180002', 'limdonghyun@prampt.co.kr', '$2a$10$y2dB6gd7dv4ga3rwTLzfxu0.ZTqTAU8NK8S7SQeOqHricptMj6TYa', '임동현', 'HO12UFRLpxaCFom3AX7X2lp64RKtOAneeqssaNTmYcEmUNEflmTc3ks=', '80f12df0e3716a48d956501b04e29e6f896c263bccca806fda61979cd9f6f697', '학사', DATE '2018-03-02', '개발', '일반직원', '중급', '재직');
-- 강태호 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180004', 'kangtaeho@prampt.co.kr', '$2a$10$Q0JfIeqK7s6d9HS6SCuDVes354wz4QiiWk./2tU14d036t3/qR5.u', '강태호', 'FZTA91nKwWYyld7MtiRrIB/ifnIpmDBoOrKHOCsPSCxiH6562i3seE4=', '20cb18c97163b5d45d86e198ad8fd56a4a4b5668e64ac9be24d06c95159d399f', '학사', DATE '2018-04-02', '경영관리', '일반직원', NULL, '재직');
-- 이재욱 (개발 / 고급 / 퇴직 / 마지막 근무일 2026-09-30)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180005', 'leejaewook@prampt.co.kr', '$2a$10$kjPwVxZ74Hcgc2no6TxOTusyfPmZppBTco.iKkmG0npLp4r5iRJsG', '이재욱', 'YQZBqpo+WDVpC+TT70QBexJBN3DO6I5l0Og/RnglhBZaU91ttova8hs=', '09b46c01fae0e7616632d784e98bd5868c45e694319f33d7ffc56eb04b520eba', '학사', DATE '2018-04-02', '개발', '일반직원', '고급', '퇴직');
-- 안수진 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180006', 'ahnsoojin@prampt.co.kr', '$2a$10$PcdCOOAwxArrXRo17TWGYu1KAl0M0FkHceEJaj9x961qoE6F/A74u', '안수진', '2JTvfhf/a+EQvW98Wo1OOJwTntQXI550ebKFcwxInB/W6wAvnoqgA8o=', '148030dbc06c0e0b1cf6cf907887c24d4b76b196153ebb1046b737f9c5107582', '학사', DATE '2018-06-04', '개발', '일반직원', '고급', '재직');
-- 이지수 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180007', 'leejisoo@prampt.co.kr', '$2a$10$4Dhpnjka2A9nsE716Qg7Uu6MvK.wGrh3mGlLBa1vlDAinDI7u2ExW', '이지수', 'Cdrl2Ff9h+ARONc+naY/0TJt7QhCjthApTjrWmqMhhpWga/NZBxseLI=', 'ec568aa613edd532d5979982fba80d4e2cd6f9f8f9b6a8abfdd65afd4b8e3bb9', '학사', DATE '2018-07-02', '개발', '일반직원', '중급', '재직');
-- 홍서진 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180009', 'hongseojin@prampt.co.kr', '$2a$10$RTdNVeuh.u318TAuneq.neM2DntDve1oBAWgG8G6BoQP2tE7N/C7q', '홍서진', 'i4TrOLBetgQJUzkxp+0qIyZLcMCGdTVdSSUlTHcB9cUy2uIl6gVyc88=', 'f3aaf6d2539431e6ef89bf317816b054df2250de722422adda54321f5e90de32', '학사', DATE '2018-07-02', '마케팅', '일반직원', NULL, '재직');
-- 전상민 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20180011', 'jeonsangmin@prampt.co.kr', '$2a$10$S6WvadL4vB57dpBEMs1O1ONghFi6n.KPdTz3OfgDqJxNRF5htAZSC', '전상민', 'qo3LRo8hqnKlPUOxJqRl30PeBe6mqBzcLvZjcFN3nlNuX2JnYWEpczY=', 'fabcb8c432612eb64d7581fc3c44c290a6c6eca179f3c8064bc5ed03f87e00a5', '학사', DATE '2018-10-01', '개발', '일반직원', '고급', '재직');
-- 강민호 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190002', 'kangminho@prampt.co.kr', '$2a$10$eBuu9ikmOubpHC91JC2INOBNV46hhz8JHL5enfmBFBCkE4Zb4m0RO', '강민호', 'ziFFN/EJpblo5Xw6Ui+OPYEMs7pPXXqey+knVthYmJSMGoPEwjTzpp8=', 'a8dfc6fab064dc0993cf8b097dd7562e995e27b004b7f939fd4a52fe827ac3e3', '학사', DATE '2019-01-02', '개발', '일반직원', '중급', '재직');
-- 서지영 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190003', 'seojiyoung@prampt.co.kr', '$2a$10$dwgQAeCAPAx8QzSk1/MA..1Y7KtFvqf/fTdyMHbqBCpYy17h/MB.e', '서지영', 'GVJ0KgPreY1dXCdmyguXhuSJW6glkYq2BljapzLMuQ8EJ+nZ6y5aD7k=', '328be65e4ba43dd8e863624d24a72e71cf1bd86e2a4972090987055a7e3a9776', '학사', DATE '2019-01-02', '경영관리', '일반직원', NULL, '재직');
-- 배수정 (연구개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190005', 'baesoojung@prampt.co.kr', '$2a$10$qyjUUFu53ZQ0y9M5CB.HteS19hnnFEt27da8biPxrBaqF3jF4GRyO', '배수정', 'fEuujXQaocXerlLVHAg6T/RATKhvrls6dfyXS/wxNLrJO4mFkm86C2s=', 'f6a8f120e916e85a8c8517a5a24f46ca2cb0ff63d425ec16bb2780aad39550fd', '석사', DATE '2019-03-04', '연구개발', '일반직원', '고급', '재직');
-- 서태준 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190007', 'seotaejun@prampt.co.kr', '$2a$10$MLyX0o74aUNWGoJjspOzdO6iC6fwC467o/bXiaFOj1K84vK.c8KR.', '서태준', 'sRkkJYH4O1JlhQ5FuW3e/D6oN3Gz8vukudad9mK+XWrfU0IfaL8/Ouo=', '45d0a2c8b05a761637f5f2446435378377c5f5f8eabd29878bb386ad20039b16', '학사', DATE '2019-03-04', '개발', '일반직원', '고급', '재직');
-- 신재혁 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190009', 'shinjaehyuk@prampt.co.kr', '$2a$10$JXel2ig0QqhH1mzy3ZbDZ.0EMcAt6icPpolUG0h4Te/VEFK94SqV2', '신재혁', 'CyNTASTSg35kDQVhOj8V68njbktcvyrt1xs3nfPUobHPSzA9LFYREEc=', 'e319a2048b3d635c8e9233fd8af6c251097724eba0699962e48e3e54cd74fc04', '전문학사', DATE '2019-04-01', '개발', '일반직원', '중급', '재직');
-- 정다혜 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190010', 'jungdahye@prampt.co.kr', '$2a$10$Es1nsYXyQTKa4jY7bzitIe/8EsIbuEfKaKSgQpuKgUKaYPWshDMG6', '정다혜', '2LFUhtRifXoWQIQ25dacpibGZ4894NjrXjmXv/3xkPp82XK334YnzA0=', 'eed0457d0dc143dfcadcdc2a606d1129035972a89ab4533a1e311fcc1c3bb5c6', '학사', DATE '2019-07-01', '개발', '일반직원', '중급', '재직');
-- 진수현 (개발 / 중급 / 퇴직 / 마지막 근무일 2026-03-31)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190012', 'jinsoohyun@prampt.co.kr', '$2a$10$s1mVRmZ19oExoJPBhZFxpuObaW7QOUQLlBS2IjvwsK1lw0Uc178gG', '진수현', 't5v1V/1CZ2tGOEKIGA8P3OgJHRmQ6F8MvKfRYfOdBtOCjxsvyOG5pgI=', 'bd5bb62c98a9e6b263c809592438e5d3aa50743d06bef4857b07a986d4d00067', '학사', DATE '2019-07-01', '개발', '일반직원', '중급', '퇴직');
-- 송기훈 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190013', 'songkihoon@prampt.co.kr', '$2a$10$n8l9hYBl2vvsmESZfd6biOVgvtEA0oygLuYLuErpVGz2sxd.iYj.W', '송기훈', 'OohJYuZbSYzFeVibArsDeQCcWbc5QhGbjVGkmidpxs+MCPforWSh4Gc=', '15dd306a4abf177ab66521c7292eba55fc4ea4e2f3ec94b77d7f9face54af9d0', '학사', DATE '2019-09-02', '개발', '일반직원', '고급', '재직');
-- 류승우 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20190015', 'ryuseungwoo@prampt.co.kr', '$2a$10$jUriJcR5TuMe3R64L9/tiexfCjZdroYsXCudfTgfwjqN5LTnATpBC', '류승우', 'oHS4jNkkTVJBilisESagbed9JpxCTMopVeqwym4BrmCuld7mVj/8AhU=', '00ce45afced7d2a7353329ec310fe3a11b549fd4b675f24d32f004b83c995aa8', '학사', DATE '2019-10-01', '개발', '일반직원', '중급', '재직');
-- 문현서 (개발 / 중급 / 퇴직 / 마지막 근무일 2025-08-29)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200002', 'moonhyunseo@prampt.co.kr', '$2a$10$wEj2bVNoh55l0P/H9kwfB.L/Ue3XPn9tVhdT8n8r/VegmvworPzvS', '문현서', '2px1sk8Hay4BzTD4GJ6S7sqzykh5ta4F10NsUqj0judd8tnxIqKY0J4=', '64b9d9b809027a19da62d0927cfa5ae3d8f6e30bc3e301d2629f877085f2b596', '학사', DATE '2020-01-02', '개발', '일반직원', '중급', '퇴직');
-- 박민수 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200004', 'parkminsoo@prampt.co.kr', '$2a$10$m/JUCoto4cQXfTgROVzDmO5vIOY4.OaDpjJIN5GlKLwOxJ/Gtd7bO', '박민수', 'ln4SVvfWshdbUG9YpkoaSU64WCL/Ti6oZZ+nz5j/sxq3qBoxdT69X58=', 'ad52471fe4f3d6c07ce3035aa88221f3523e28990dd0993810dee8be5b1be53b', '학사', DATE '2020-01-02', '개발', '일반직원', '중급', '재직');
-- 장혜린 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200005', 'janghyerin@prampt.co.kr', '$2a$10$Xi88YHCZGRThzUJVDO8nw.eg/yzGWlXc7YYl94iJnVLL.vWcGBtOy', '장혜린', 'dGgY8qL435xqVPBVTewap4MrvnTVy2huIJ7KA2YnVerjLeVyYIGNcJs=', '6719ec6fc2bbde3a62e796d269ce71d3597955ea60f2e137f3e32019c4a66e00', '학사', DATE '2020-01-02', '개발', '일반직원', '중급', '재직');
-- 황준기 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200006', 'hwangjunki@prampt.co.kr', '$2a$10$9UDQVIY/bbSYkmLzqvtNPOh9P0MtsKNvJmXAVizZ6S6ZsWm0Ci/Hy', '황준기', 'NlLrn5lpcnVqYKva/GMzbavrShqYgBAbmWTR0cOLzr1oyKzjPanQ3Xw=', '0ab13f89d29ac7b6759b0bb347fa65c45ed00e15471ac3693aa71333562fd50f', '학사', DATE '2020-02-03', '개발', '일반직원', '고급', '재직');
-- 문수연 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200007', 'moonsooyeon@prampt.co.kr', '$2a$10$XFQqoPwkoyNbAABMWMWX0ukXXFUPZVI8.kCoX7yBZu5Q3LdFfYQSS', '문수연', 'ybNOOzSdmKnL98YuQsFs2VvdUh5j6Lcus/QpkuKRqllDnTeIrZWiNDI=', '88f6f0a901a39147eb4e0aa006582d6bdfbe3220eb542c5d5cd7e84391001a9b', '학사', DATE '2020-03-02', '경영관리', '인사관리', NULL, '재직');
-- 송지혜 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200009', 'songjihye@prampt.co.kr', '$2a$10$x9UJ/kd.l3qA10TUTdFHHu4Qb..CH8U6GJo2WoBENoRk.6X4ZCHsS', '송지혜', 'Yc+l7E3aQSLOJOdISOD75S3saPiOPFi5ia6AxCJrfKE853fyfCUI0MQ=', '4bb207047068e7f271bdfa05c77b4b6628f2ef6789eec3fdf075a12336cc0ee2', '석사', DATE '2020-03-02', '개발', '일반직원', '중급', '재직');
-- 조예진 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200011', 'choyejin@prampt.co.kr', '$2a$10$BYBNdi5f8XhUOJ8066h0H.QaKLCB37ubFG7bJpHWWPMWAU3hoFeEe', '조예진', 'pwt6Em2+kHPCify5HkaHcCCbgp7OYKW2EjOnT9IcZ18Amg7D8JbCzwc=', '478c7654fe17d8d566831eecc36d49e6fae2cd1d315070782f7916b3c221638f', '학사', DATE '2020-07-01', '개발', '일반직원', '중급', '재직');
-- 권태윤 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200012', 'kwontaeyoon@prampt.co.kr', '$2a$10$y6zstrmlgcaZ/CfuC7qxNeiLn.HpMTC1q5ziZBPYLGIlNOpYsDdbW', '권태윤', 'kE33WCdpCZQgzkgiJIOdmi4/MfSwWAu7LhZrqIAuJ67YG9u88AY57Gc=', '4ecab6e434abb39fcf827762ce6b7442b09e0fd72803e7a63d7ab31629048883', '학사', DATE '2020-09-01', '개발', '일반직원', '중급', '재직');
-- 김나래 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20200013', 'kimnarae@prampt.co.kr', '$2a$10$SKXp1QqfOm7.r9lIFKP68ueHJ1qIF7q/IXGQnZf3uV5RPakDnmQZi', '김나래', 'fL8qDpOClu1QVa6ZMOXz0s7U9SP+RZlozvUpcQx4V5AIMDyrcsSlUHg=', '17450c9a6952c9572ad133a7caee84b5769db42e8d2d9a544924a933daa7a9dd', '학사', DATE '2020-09-01', '마케팅', '일반직원', NULL, '재직');
-- 김지훈 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210002', 'kimjihoon2@prampt.co.kr', '$2a$10$jzBE.ieJHUZHO8FuzK0F9eMUtfREX.j7Q/U.uCjfE2pSW03OLWX3q', '김지훈', 'FVpAYTcVTwwJAriUyheGzw/u0trQhy3FnM8+bmHDNtbkxOIlAU5J/BU=', '40dbca10a2a4e80039bcf39eb96f505151b6c2da8f0ebc033cc65149dc5869fd', '학사', DATE '2021-01-04', '개발', '일반직원', '중급', '재직');
-- 한지원 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210004', 'hanjiwon@prampt.co.kr', '$2a$10$V7kCuH/6Vd5qyebzDbNN.eOTuVNjPbV5ndQXTnrqZkCwc54SK9qUi', '한지원', 'OeUywATONWOvFqeqzDtFI72DKpNybedLkeObMdbwNt0crw98ifZDXds=', '013c034724f2b37dbf2503cff016fb028d3f509bc5b6685234a07883d5a2207d', '학사', DATE '2021-01-04', '개발', '일반직원', '중급', '재직');
-- 허재훈 (연구개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210006', 'heojaehoon@prampt.co.kr', '$2a$10$Gz.Nw/e0BEufG67IUtTbPuy9Sts0i2V1aoHSEcylQXCIvHepTarum', '허재훈', 'LGWgVg3FMn/sEqTgbqeONDsVr0rcksGitXJoOfYTZWUn5s8pgy3Kic0=', '49447356778da6975c350b87e5fd6410860f6a074e0da2723cb48e590bebd831', '석사', DATE '2021-02-01', '연구개발', '일반직원', '중급', '재직');
-- 최우진 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210008', 'choiwoojin@prampt.co.kr', '$2a$10$xrM7EUA94MH8Ak0UrlHi9O4ZS.BXiTWHN/d6IWFf8GEwAds7wr85q', '최우진', 'Wr2ZRetzBNwkwKUHts+RFt6+YOsF0jrrsQ4mmoVUoN9JVr75aYpPd1A=', '3d9be8fefa720cf03de76789c4ae6509c8046ac2264347e462a514489a2bdd6f', '학사', DATE '2021-03-02', '개발', '일반직원', '중급', '재직');
-- 양성훈 (개발 / 고급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210010', 'yangsunghoon@prampt.co.kr', '$2a$10$YON.LYUFSsVhAzIB5F.eu.7q17TyqWGK5kmHgA7aM3GiM/lbw6b/K', '양성훈', '5bXAsmwwCRmuNYIbF5t+6vjM5kjKaWMDVfWdv34wFVvNTjABmVSmcos=', '4da10ec61e8629f69302a438dd1e20fa945a54d96007428a4b50af05515d0dee', '학사', DATE '2021-04-01', '개발', '일반직원', '고급', '재직');
-- 백승호 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210012', 'baekseungho@prampt.co.kr', '$2a$10$J1Y/Rmh10io6Uwilj4uLSe.PIqFb/gUAxgEUrSb83RlJfqCe5NeB.', '백승호', '85vJmY7R24Le9/N7wW0foK95u7ETPF+ZWF92Mbc3CBfJUx8rL0C+Pbw=', '408da44fa74912e551751649d1f7182fea3814946e511307ad129d905859deac', '학사', DATE '2021-06-01', '경영관리', '일반직원', NULL, '재직');
-- 오승민 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210014', 'ohseungmin@prampt.co.kr', '$2a$10$6NDPCWXXc8BgQto.yO0k8.8c6n8IUla9Z8p3yEesiP2FYzoTJUHQi', '오승민', '9C0xXfhCBn8E9nouc4R9R3E4Ppi+Inz6Q9/CrFRioCOC45XZZM/BUTM=', '21196c95ce4339acbccd36a28c0b400327fc58d2b741c12ebd385cda9f67324b', '학사', DATE '2021-07-01', '개발', '일반직원', '중급', '재직');
-- 황수빈 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210015', 'hwangsoobin@prampt.co.kr', '$2a$10$et1HkgWuyVHbHECYm3FyiOW0WIzsTArPi2aysHz5fsz5mP4JdFOvy', '황수빈', 'gEgvAo7UBG78TvkMQ0urwdxSOqBffMFe+5FEvdg/kisDQnTD2ZJgk1g=', '22f65bb30d5f36e7b8f6d0416c3d6389b25805da5d90ace5f56ccb4edf3d3b60', '학사', DATE '2021-07-01', '개발', '일반직원', '중급', '재직');
-- 백지민 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210016', 'baekjimin@prampt.co.kr', '$2a$10$LBzzl0IA.JfIsPT9.1H3Z.J0VCdKxvN0VofLATzj0lxrHaYVoE71a', '백지민', 'ZqkSBv5RQvPuPWPPe0NoLOBTo8K3MBW/va9rXD+3DiMwMxzBBzdd5Hk=', '682327feb5be0e786514d509190a43f2b9f1b50a9741cb92bee132934675238c', '학사', DATE '2021-09-01', '개발', '일반직원', '중급', '재직');
-- 박준혁 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20210017', 'parkjunhyuk@prampt.co.kr', '$2a$10$UZiVNa/5XDJbpBDlI48DwuCYhEWg9hO9psrVyHzuuqt2j974YD1Ra', '박준혁', 'gsmoEYXvn44jB7avJegTdQv/7BPx6DUmGOaXwh60tsrq0Djpa8r0+Zk=', '21498fbab303ea740ae324efad1f046536b113ea3c87999123f7c511dee3c86b', '학사', DATE '2021-11-01', '마케팅', '일반직원', NULL, '재직');
-- 고은지 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220001', 'koeunji@prampt.co.kr', '$2a$10$P8DTO7ysxefRraL8gOFvQufHY75sPLKqBHrWaqjoaT5PDTIGQCEdK', '고은지', 'rkP1HEbBTdGGrohA6X174UYVZqJlZs+7FrDedh0vuCQcbtfvX6mEQl4=', 'ae629a4304c899e3b4a5ee5b6ccb245cc9287c24c20bc228dee2d8ed00768742', '학사', DATE '2022-01-03', '개발', '일반직원', '중급', '재직');
-- 서민지 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220002', 'seominji@prampt.co.kr', '$2a$10$zZwq0/6DgMUXgDk38dWl1uRkUdRgB5wob09yL9jjEpqH5nJp/zjB2', '서민지', 'iNw9y9k910sies+QSaq7B0FPFJ7cPzFHAEW7xeqO4JSjRpIAoXx35FE=', '7835bed7faab6617a9a22780d8e9af4f85f94ef8689a4748b864a67da4d003ab', '학사', DATE '2022-01-03', '개발', '일반직원', '중급', '재직');
-- 조은비 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220004', 'choeunbi@prampt.co.kr', '$2a$10$8xUXWuwiGpQNPmXIpQ1Mz.fOcw2GLq4jrG2EUbvhyPsMBZhWlFdES', '조은비', '20VUXDZImx5TQCH+5u9hc6FkAR00LfpfwCLKqkF3EnwTFE6blWsFMJk=', '50a8e8add70f3772f3a963892ba07b0a753de10fd6ebf6fe0748613c16f10aca', '학사', DATE '2022-01-03', '경영관리', '일반직원', NULL, '재직');
-- 남윤아 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220005', 'namyoona@prampt.co.kr', '$2a$10$L7xocUDL009BbHq9Hz3SD.3.BK1dp7MHMNlsEze2Nuj.9hBcGtvPu', '남윤아', 't/oYIBvfx2Hcwh3WMELaBWJzCC37+gC4Bx9MFtZyUXT/bfvLiBUOxIo=', 'ded6d9c339b0a2de970ab2721fb9ab85831bb27637bbcdcd3644f6429ef27d52', '학사', DATE '2022-02-03', '개발', '일반직원', '중급', '재직');
-- 윤성원 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220008', 'yoonsungwon@prampt.co.kr', '$2a$10$VgrG9dPntUw3hiaa6kuDQ.ly.pn0N6MEhKgkXno5ZloqE7U8dMoc2', '윤성원', '+ZwXobIolwhIEuAAZmFA42xf/SRly41Ai7tmB/og6V98I+37tiUuILA=', '7d777c5edcfc809aeb27587eb0d40f03dde9ecc53aa1105a8afc56578a6e3af0', '학사', DATE '2022-02-03', '개발', '일반직원', '중급', '재직');
-- 노은서 (연구개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220010', 'noheunseo@prampt.co.kr', '$2a$10$SoU/7pmnaILdRAcehW3cV.4BRrgp.GAjd0UAYMSVhLFqtH5xuNRuW', '노은서', 'rLIAqjbVi1Hjt2IdkC8az45VYnXkx9axMTxBkanLYYvRgyK4O4ifpVE=', 'fdfe95aa6ef797d5dae5812b72e7fbbbdd6123fb780e6e08b8acbdb9ab7b6d8a', '석사', DATE '2022-03-02', '연구개발', '일반직원', '중급', '재직');
-- 안현수 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220012', 'ahnhyunsoo@prampt.co.kr', '$2a$10$phchgu4LWW/IjI8ZpX/cmOnKziBXFfHBSSGdOTXxPzJVPZCCovyK.', '안현수', 'iE2gqMBm4GBxRMAU3dQ8TPPHqTGj1LscfoiLTuaTRu50cBMOrDdouxY=', 'a325741cfd1ccd449f0b63f58bfcfa84be967be86dbafacf9943bfcdb3fd573f', '학사', DATE '2022-04-01', '개발', '일반직원', '중급', '재직');
-- 전민영 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220014', 'jeonminyoung@prampt.co.kr', '$2a$10$ZMH69YHtUDv3zD5K/x/mXOGw7bCDDHyuTOPYp5wl.By6iZFVSQ9fa', '전민영', 'vNnO0zCKGpdQG5z/GXKpKUtQNGFpjG+P2uoS8UnmGtwx/OS7lyOhjhU=', '3d013eee751fad984349ea056b9e7b542c0f79e0b830e99318a495f365789517', '학사', DATE '2022-07-01', '개발', '일반직원', '중급', '재직');
-- 임채원 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20220015', 'limchaewon@prampt.co.kr', '$2a$10$HuGfEVK2UqjZlW2v1uQx.Om4upfoAC/ajI6bwY29wa48U/Cpt202K', '임채원', 'GVAg5Yk4lJDgOAPvfg/s3oAARTVy6rzAyoDEgyOE/COzwBZmbJzAzfU=', '3d453a3972e55f070b3f13be021929bd5d36fca5ace88d59bffa2a608c96c992', '학사', DATE '2022-07-04', '마케팅', '일반직원', NULL, '재직');
-- 신유진 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230001', 'shinyujin@prampt.co.kr', '$2a$10$QlK6ut7aEAdvedmf3N97E.LOoA/LKylXx3WQ2l2qM.iQwwcLFf9LG', '신유진', 'hKc4TKIMn+5dJKJdoSawHnEBZLf1HyWUGL9yQE0/b5FxlKDPsyeQzik=', 'fd717f988191b7597b67d6ec462947dc2d8827698841b1b7e95127a35bb8b6c9', '전문학사', DATE '2023-01-02', '개발', '일반직원', '초급', '재직');
-- 유진호 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230003', 'yoojinho@prampt.co.kr', '$2a$10$CW2DFduxRgW.QJv6GVZJeeGkBuDyuKjRC54jRcxaxZC5Dp9nKmeWq', '유진호', 'eBIYGqPKVzhZKGF5ouNzoGZ3JhqXu5TusP2Fcd0d0KXnA0ISRS6U6oo=', 'caf9431d5f5539fdc05c67800210175518862e97c58e44cefb305d0295fd3187', '학사', DATE '2023-01-02', '개발', '일반직원', '중급', '재직');
-- 홍민기 (개발 / 초급 / 퇴직 / 마지막 근무일 2025-05-30)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230005', 'hongminki@prampt.co.kr', '$2a$10$myOD8Vwg3pdNnawUvrPVDuEoBXTrBNl/ZGZWd2As7rBvL6Hk0ru1i', '홍민기', 'neSsqhYXpEFb5wGd/OvL0bPNIlGfXAH5Lxtcq4byGBHQMuqWfLgZHLk=', 'fbcea2124296c1c3c239de75bfcd7103b51717be4d36d106abfc02c738a72cd7', '학사', DATE '2023-01-02', '개발', '일반직원', '초급', '퇴직');
-- 문태현 (개발 / 중급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230007', 'moontaehyun@prampt.co.kr', '$2a$10$AkymNIV/AHssUy9CfiozGuZeluWUS9QYSjPd/x.yNEdH3QAUMnasG', '문태현', 'uc9Iv1pp1VvF5GOxVNoPGxeAOFVcjQN1BSzTc6hFf+oCLIabEnjzIYw=', '53860cd2a2d97b61adc95bfd8a62b28b02e397c31778e68096e6a50b7f87956e', '학사', DATE '2023-03-02', '개발', '일반직원', '중급', '재직');
-- 서준혁 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230009', 'seojunhyuk@prampt.co.kr', '$2a$10$KnoBA1IrkTq9W/H/qqD/aOdef2Xb6kEpflSSGjI9rB9IqjKvS6FVC', '서준혁', 'BomA4h3DNtDU8O2xeNtShKQuagtva5M8FoarACsEm/LW3ks9M9IEsBI=', '255362af6d55fc7dccb0369109a0a576e53fe92e3791779cd186b00e3eb3360b', '학사', DATE '2023-03-02', '개발', '일반직원', '초급', '재직');
-- 박서연 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230010', 'parkseoyeon@prampt.co.kr', '$2a$10$MGIqwKY/30B6ByC09fxeAOGnheNfS0MNH4VhMQiorzo90ziITpi2W', '박서연', 'md0PgsEoCur/il9ruQZaK+ncPSA6zj9pwWBLmFWljdBMNrtfu3HclJM=', '1bf4a0a72a7fe99a6ed4731080f6152b77e171b99d7006f56bca237396dad36b', '학사', DATE '2023-07-03', '개발', '일반직원', '초급', '재직');
-- 안재민 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230011', 'ahnjaemin@prampt.co.kr', '$2a$10$NFTltAsoTqV6ml.HQX98O.nDJmyCPvosptA85OQtRDAJunoli2tsS', '안재민', 'z7QarfPJchCfaLr6eQ0zqHNd3UdMes/Jc6r9C7dE+m+9byf7cRz+m3w=', '0b65a22e6fb0683f51d6d7f067284fe9cabc6b82e2953bfe52960e4e7d7b69b8', '학사', DATE '2023-07-03', '경영관리', '일반직원', NULL, '재직');
-- 정유나 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20230013', 'jungyuna@prampt.co.kr', '$2a$10$paDUWRhV8ehYMWpwTOMcrOxUAL/L9ex3Mu6Tas5Kv7om1skifgMgu', '정유나', '4Udao5v26eLWdKVtUdFiGz1nqw/2lbVMrKWub5/8ZjcITlUyGenNy6s=', 'caa8254b24b3ebeb8a55a6df849bf5b5465193dae0037b94fc77b404e5e8647a', '전문학사', DATE '2023-07-03', '개발', '일반직원', '초급', '재직');
-- 강예린 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240001', 'kangyerin@prampt.co.kr', '$2a$10$.8JFgoRs/q5ctKVMWorVo.LiHSdI04b8WWVO9pGxzLZkFaTB1zvla', '강예린', '5U6ikZzLt/G9zM/ya2262F4jAWZd6Gjbhtro3HAmnn+lz8ftVNsKbIo=', '65187c370ba5ac1f2b46810323755db7f50babd0df114493abb22ed0348d8b83', '학사', DATE '2024-01-02', '개발', '일반직원', '초급', '재직');
-- 이도윤 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240003', 'leedoyoon@prampt.co.kr', '$2a$10$W0oldQeRMYeYWUwc8fBpo.UhGOfEC9OrBCJ.jZT.a/0M2qOjIOjmy', '이도윤', 'aIwqCbQbUD4KkXurgGvg1gdVHOzuT1CL+tvTEU8q7HwpQd637L/KOAw=', '30b2f3a153bb0124e841a520a6c83a80df0503ab2ba2461f614fd1d61fe24569', '학사', DATE '2024-01-02', '개발', '일반직원', '초급', '재직');
-- 이하늘 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240005', 'leehaneul@prampt.co.kr', '$2a$10$yqW5Mom794MhULzxE3zBN.DlyRftldkx8NTPUGjVclItF48zrJgzW', '이하늘', 'pZpjSSMhHDkMNptvpQK3zmRjb4TqTL8IFSVtRUGhFade4PN2v3j33KA=', '27b32f90c1ac3594086709e03f2ccb2716379ebd32f8b434382e25bd914b935d', '학사', DATE '2024-01-02', '마케팅', '일반직원', NULL, '재직');
-- 하준영 (연구개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240006', 'hajunyoung@prampt.co.kr', '$2a$10$P5BMkjf6qFE4AuBZ4lUtheqV8m8r1bMlTNNZzsup0vcgRTSMYrSRW', '하준영', '/oXjmjN+fVr5V2kTsp+ShIFCcbmqAr9PQ2OgcMafIEvEJjlFIFM7D9Q=', '45a2bd0f9d936791d66af2ad14eeb449f80a3a20bb9b68bbe3dcbed76cbab9c2', '석사', DATE '2024-02-01', '연구개발', '일반직원', '초급', '재직');
-- 송다은 (경영관리)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240008', 'songdaeun@prampt.co.kr', '$2a$10$hT1sQmE3WcvE7T/utbwhL.4/LwrJ/RnUZ/Rc/rLPj.8jCzHlwLIhS', '송다은', '8j2y82RgUXp8IzEq8jlt+qbQM3cnixTP4kgle9ubaKurKu5cNuzYkuw=', 'a3ad9f3c4523eab09e7256c26ac56c3d7fe8ddf8d262660ee71f7c8e5556368f', '전문학사', DATE '2024-03-04', '경영관리', '일반직원', NULL, '재직');
-- 한도현 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240010', 'handohyun@prampt.co.kr', '$2a$10$x5XJagrtEFG.oT3QLy2/tO1wPW3Aj.2uYn.r1dkoxl0q8nyCDQBg2', '한도현', 'zke/iwX1oZ9ziKG2NxVgfd3IP6+UNQvMcvhl02emgU6Jns45jDirRZk=', 'c2d642f09cf720627a901db507b30f2c5df310dc4c52de6efcc9bfb2af39b5ac', '학사', DATE '2024-03-04', '개발', '일반직원', '초급', '재직');
-- 오수아 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240012', 'ohsooa@prampt.co.kr', '$2a$10$6o0Vb6LHYw88vbLOIboSyO2NSSAggDUR0oOTqn47LH7CHyTNWOhtu', '오수아', '419ZIYPkkIm+zBE6Cr2YaFqunwW8NrBXTxH20FgcwU8oysCud34zklo=', '44ac60dadd655f885270996f073076ef844ea75eb698022cc29f14f853d26261', '학사', DATE '2024-07-01', '개발', '일반직원', '초급', '재직');
-- 최현우 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20240014', 'choihyunwoo@prampt.co.kr', '$2a$10$t6pRYeXAgkeSE3UYbTqTzOcxA6rPem4HWi4l7VuasomYV1En2fo3G', '최현우', 'kcK1MZV2HlHMBvQk5LQPGbGXiwWOau1shS0NcvFo7A37/FPoSPsE6a4=', 'e39aef11cd65069f8914b96fa88cfd7894705a2171ba404798e6da6b376bde2e', '학사', DATE '2024-07-01', '개발', '일반직원', '초급', '재직');
-- 송하린 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250002', 'songharin@prampt.co.kr', '$2a$10$jtACjDkWY92dRsjl2Yy9EeGJvkk0r74ULs33pSyBuwQQIC1CqIOOu', '송하린', 'qVNvhDNRq/Lv+W8/8AjXkfGlpI5Ook9iCyLYEpXXx6/g4/GEAswER88=', 'f60576a54e7c34936b8db3933834e164be2c3309b1918f76ffd699518d2c9c00', '전문학사', DATE '2025-01-02', '개발', '일반직원', '초급', '재직');
-- 윤채원 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250003', 'yoonchaewon@prampt.co.kr', '$2a$10$8YnDV/0/gqMXaBuaUMgnu.0hgni11CwB2BmoQPI3lIyHPoosbyb2S', '윤채원', 'Q4cJtvn1BEDEEpoMykuA2i+Z5wyYmnJ3vLG7W3XXANz8Th6gj0Xkm7w=', 'fce19c4a2c8ad828a948e608d3e1984e879068c6ae62c91176dacea8ac2b6b39', '학사', DATE '2025-01-02', '개발', '일반직원', '초급', '재직');
-- 조민재 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250005', 'chominjae@prampt.co.kr', '$2a$10$ERQ5YjWDfbvdiFSdYzAw0OQS9wj1f4PHeIFYMOKY2oQPGjAPDA8b2', '조민재', 'izw+zBfe9KQ/87qQbxhIcw1PIhLr3v8ijqVTQkphqi2JZJTZkHxX4X8=', '4226e245a50694d8bd631e568f8350ce96f7dce233c850e2060f7a322062819e', '학사', DATE '2025-01-02', '개발', '일반직원', '초급', '재직');
-- 안태민 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250007', 'ahntaemin@prampt.co.kr', '$2a$10$es.TmrUj2GE7aWtPUrmt0ezFgRZmU1W.gd4hH/nUH9VerpN/PSof2', '안태민', 'nDG6+TZEdzy9mozROBh28Hp2fsnM8v1f2f0Qag+Rs2rl7v5tFqNFPro=', '6f74aba9137b822b87a577096661f1b377e399508f92e32a56261bfbb9545158', '학사', DATE '2025-03-04', '개발', '일반직원', '초급', '재직');
-- 정우진 (마케팅)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250009', 'jungwoojin@prampt.co.kr', '$2a$10$6GssnR2gsG7eZRKuNhQLsu5OIKkoQXMKAxBR8OEh6GDXzo4OqntAm', '정우진', 'GJ4G7tq26Ez3qre7d3Hjc0TCjPuqEOpJft3px+ZzotM4WqneT2g9wqk=', '0668b6bcaea1ca8335336a4539d4681da95e70488ce27b0d3cfda0af50a2bb86', '학사', DATE '2025-03-04', '마케팅', '일반직원', NULL, '재직');
-- 임하은 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250010', 'limhaeun@prampt.co.kr', '$2a$10$d6DgB7nPTu7slOyc2mECBe7pnQ7laobrKSL5gcv4UO9q1qe0gz5Wi', '임하은', 'V8j3OSmUbFQdrTkdXCx24Fczi/8Q+vIN55g1N8svBGwBuVMjTWeDHMk=', '7963caeed60145465ff9764390d1b57d66dd16c80261fe91d3f2c17ab7c4a2cb', '학사', DATE '2025-07-01', '개발', '일반직원', '초급', '재직');
-- 장준서 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250012', 'jangjunseo@prampt.co.kr', '$2a$10$U4xr05SLNwtGRISkDenOsO3/CkbNyxG8qVors46QTop0BduCWigem', '장준서', 'UAeSaQds3BHazDuPIzjvxpBVLg2Kgqg3fx5ewoVk4RJjME+WfzlHKXI=', 'a9de9e6175b199fca7503716daa0d4db73558c6f3c0cee3f97aae96e5ca36e1a', '학사', DATE '2025-07-01', '개발', '일반직원', '초급', '재직');
-- 차민혁 (연구개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250013', 'chaminhyuk@prampt.co.kr', '$2a$10$2x2LxLyAKS4oHx8eeKiwP.Nl10PvvtATzEH4z81/eDmAuLEmw1kj2', '차민혁', 'mIfwnwxtvNdUvLG9nvQZctYlnmcq5LjTU8Qxa7cX0ZvKi/nvJpFdFfA=', 'af072251942c5e93634f7811dd1e46dd85557cad5a779274779eee9d4e5b44e8', '학사', DATE '2025-07-01', '연구개발', '일반직원', '초급', '재직');
-- 이예준 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20250015', 'leeyejun@prampt.co.kr', '$2a$10$9zjPW1t0g.JY9H.UY.ZPje8lu.p6TS7AgxYUdEwnqK0.A684LpH52', '이예준', '0Tug+r7xT0ADbNldFXD1PvglTMEVQb5/nl5FcyaTFn1T2gp+Zpf36HY=', 'd8bb239669cd06f7475310e70f46fc7b56e5e2f228ef923874eb38932c36dd68', '학사', DATE '2025-09-01', '개발', '일반직원', '초급', '재직');
-- 권지호 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20260002', 'kwonjiho@prampt.co.kr', '$2a$10$tZbMMtTDgCIG9mqUiuUozu83X3Ewr0Xhh3ydGR550yjaLEJEkS5cu', '권지호', 'rsUCFQhks8CwyF6WPARHTb7o4xfENYLysjRnYg/TdW60fOdPWResmjM=', '77c9412523934ed8c2a9cf25e9b1b7a5e8ded8408b3f7a3f0019419bc139a59a', '학사', DATE '2026-01-05', '개발', '일반직원', '초급', '재직');
-- 황민서 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20260004', 'hwangminseo@prampt.co.kr', '$2a$10$ynmEqju.Lg5uMVuJgzAgGO5aRDLaW1X4RMjPjJB94YfLv1xwoW/n2', '황민서', '7OKe3Ak88SpKgb7OkeRa0MKwHpRUWp7S0wblrTuVs8Zrjq2PKEPrucA=', '6674b6c8ea83f1044732b10ebc921d2a2e376c8b6b5530d2bb3bba3fd7b5bfc0', '학사', DATE '2026-01-05', '개발', '일반직원', '초급', '재직');
-- 김서진 (개발 / 초급)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20260006', 'kimseojin@prampt.co.kr', '$2a$10$bV1bXTQeS8ITwt0zfbjCqOAymUMvV3f7VoXghKelVoILzXWtYUL6W', '김서진', '0+sRC2CRKHh96lweyowetxb0pbk5E4iqEIv4yO6JCzuWdGM2OyixGGM=', '7e609560f218ba6936a606e6d44ea9cf64cf690be6502331018745b00165cf10', '학사', DATE '2026-07-01', '개발', '일반직원', '초급', '재직');
-- 박지안 (개발)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus) VALUES ('20260009', 'parkjian@prampt.co.kr', '$2a$10$aRLLBi3yJ.CnrQgPWXWa0eA022wYQusBabeKDDlJO/nZE2WF4Z7T6', '박지안', '8Om5rJfzT5CDW/syRzMVf+EHRSUrPVtuKueS4b2Rxy13GfnQei1u20g=', '029a2db87b1259235f9c0375784a6efd1550cdc85f79f1a4f517a68e3e7dc6d0', '학사', DATE '2026-11-02', '개발', '일반직원', NULL, '재직');
-- 정성우 (개발)
INSERT INTO Employee (EmployeeID, LoginID, Password, EmployeeName, RRN_Encrypted, RRN_Hash, FinalEducation, HireDate, JobGroup, AuthLevel, TechGrade, EmploymentStatus, InviteCodeHash, InviteExpiresAt) VALUES ('20260010', NULL, NULL, '정성우', 'AlH1qlyEnE+gio7hwgQfsuCAdi0qOGlkGQkExCrQqjk627Lhd59H1YQ=', '2c70ede6350fb2ae78a6c61946b8860a6d199503a79149294bfd73a9314e68ba', '학사', DATE '2026-11-02', '개발', '일반직원', NULL, '재직', '3af45d2a0531c1fbe7b21de5484b1c67e9c0fc01a532cc09df2855e1f173d650', DATE '2026-12-31');

-- ============================================================
-- 3. Skill — 국내 SI 현장에서 쓰는 기술 + 비개발 직군 업무 기술 (승인)
-- 끝의 검토중 기술은 직원이 직접 요청해 인사 검토를 기다리는 것 (요청자 본인 프로필에만 보임)
-- ============================================================

INSERT INTO Skill (SkillName, Category) VALUES ('Java', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('JavaScript', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('TypeScript', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Python', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Kotlin', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Swift', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Dart', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('SQL', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('C#', '언어');
INSERT INTO Skill (SkillName, Category) VALUES ('Spring Boot', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('전자정부 표준프레임워크', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('MyBatis', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('JPA', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('React', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Vue.js', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Flutter', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Android', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('PyTorch', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('.NET', '프레임워크');
INSERT INTO Skill (SkillName, Category) VALUES ('Oracle', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('Tibero', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('PostgreSQL', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('MySQL', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('MariaDB', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('MS SQL Server', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('Redis', 'DBMS');
INSERT INTO Skill (SkillName, Category) VALUES ('Git', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Jenkins', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Docker', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Kubernetes', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Jira', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Linux', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('JEUS', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Nexacro', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('Selenium', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('JMeter', '도구');
INSERT INTO Skill (SkillName, Category) VALUES ('요구사항 분석', '기타');
INSERT INTO Skill (SkillName, Category) VALUES ('데이터 모델링', '기타');
INSERT INTO Skill (SkillName, Category) VALUES ('UI/UX 설계', '기타');
INSERT INTO Skill (SkillName, Category) VALUES ('시큐어코딩', '기타');
INSERT INTO Skill (SkillName, Category) VALUES ('Photoshop', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('Illustrator', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('Premiere Pro', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('After Effects', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('Figma', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('Canva', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('InDesign', '디자인·편집');
INSERT INTO Skill (SkillName, Category) VALUES ('Google Analytics 4', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('Google Ads', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('Meta 광고', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('네이버 검색광고', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('SEO', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('HubSpot', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('콘텐츠 기획', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('제안서 작성', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('공공 입찰 대응', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('고객 관계 관리(CRM)', '마케팅');
INSERT INTO Skill (SkillName, Category) VALUES ('R', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('MATLAB', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('SPSS', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('TensorFlow', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('통계 분석', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('LaTeX', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('특허 명세서 작성', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('정부 R&D 과제 관리', '연구·분석');
INSERT INTO Skill (SkillName, Category) VALUES ('Excel 고급', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('더존 iCUBE', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('SAP', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('Power BI', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('Tableau', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('회계 실무', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('급여·4대보험', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('노무 관리', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('세무 신고', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('계약 관리', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('구매 관리', '경영지원');
INSERT INTO Skill (SkillName, Category) VALUES ('문서 작성·보고', '기타');
INSERT INTO Skill (SkillName, Category) VALUES ('발표', '기타');
INSERT INTO Skill (SkillName, Category, Status, RequestedBy) VALUES ('CapCut', '디자인·편집', '검토중', '20200013');
INSERT INTO Skill (SkillName, Category, Status, RequestedBy) VALUES ('Jupyter Notebook', '연구·분석', '검토중', '20220010');
INSERT INTO Skill (SkillName, Category, Status, RequestedBy) VALUES ('자바스크립트', '언어', '검토중', '20260009');

-- ============================================================
-- 4. Customer / CustomerContact — 발주처와 고객평가를 하는 담당자
-- ============================================================

INSERT INTO Customer (CustomerName) VALUES ('한빛캐피탈');
INSERT INTO Customer (CustomerName) VALUES ('세운저축은행');
INSERT INTO Customer (CustomerName) VALUES ('한결손해보험');
INSERT INTO Customer (CustomerName) VALUES ('새롬물류');
INSERT INTO Customer (CustomerName) VALUES ('다온커머스');
INSERT INTO Customer (CustomerName) VALUES ('누리헬스케어');
INSERT INTO Customer (CustomerName) VALUES ('가람시청');
INSERT INTO Customer (CustomerName) VALUES ('가람시설관리공단');
INSERT INTO Customer (CustomerName) VALUES ('도담대학교');
INSERT INTO Customer (CustomerName) VALUES ('동진정밀');
INSERT INTO Customer (CustomerName) VALUES ('청솔제약');
INSERT INTO Customer (CustomerName) VALUES ('온누리마트');
INSERT INTO Customer (CustomerName) VALUES ('한울에너지');
INSERT INTO Customer (CustomerName) VALUES ('미르교육');

INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '김영희', 'IT기획팀 차장 · 02-6203-4112 · yhkim@hanbitcap.co.kr' FROM Customer WHERE CustomerName = '한빛캐피탈';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '박정우', '여신관리팀 과장 · 02-6203-4231 · jwpark@hanbitcap.co.kr' FROM Customer WHERE CustomerName = '한빛캐피탈';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '이수경', '정보전략팀 팀장 · 02-3149-2207 · sklee@sewoonbank.co.kr' FROM Customer WHERE CustomerName = '세운저축은행';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '정해성', '디지털금융팀 대리 · 02-3149-2253 · hsjung@sewoonbank.co.kr' FROM Customer WHERE CustomerName = '세운저축은행';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '오세훈', '보상시스템팀 부장 · 02-2071-5530 · shoh@hangyeolins.co.kr' FROM Customer WHERE CustomerName = '한결손해보험';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '최지은', 'IT운영팀 과장 · 02-2071-5582 · jechoi@hangyeolins.co.kr' FROM Customer WHERE CustomerName = '한결손해보험';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '장민석', '물류정보팀 차장 · 031-8045-1203 · msjang@saeromlogis.co.kr' FROM Customer WHERE CustomerName = '새롬물류';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '윤아름', '운영기획팀 대리 · 031-8045-1251 · aryoon@saeromlogis.co.kr' FROM Customer WHERE CustomerName = '새롬물류';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '이수현', '플랫폼개발실 실장 · 02-6952-0071 · shlee@daoncommerce.com' FROM Customer WHERE CustomerName = '다온커머스';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '한소희', '정산운영팀 매니저 · 02-6952-0145 · shhan@daoncommerce.com' FROM Customer WHERE CustomerName = '다온커머스';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '정지민', '디지털헬스팀 팀장 · 02-3410-7720 · jmjung@nurihealth.co.kr' FROM Customer WHERE CustomerName = '누리헬스케어';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '배동건', '정보보호팀 과장 · 02-3410-7761 · dgbae@nurihealth.co.kr' FROM Customer WHERE CustomerName = '누리헬스케어';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '박은지', '정보통신과 주무관 · 043-720-3315 · ejpark@garam.go.kr' FROM Customer WHERE CustomerName = '가람시청';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '임성규', '민원봉사과 팀장 · 043-720-3122 · sglim@garam.go.kr' FROM Customer WHERE CustomerName = '가람시청';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '강도윤', '시설운영부 과장 · 043-730-1146 · dykang@garamfmc.or.kr' FROM Customer WHERE CustomerName = '가람시설관리공단';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '유혜원', '정보전산원 팀장 · 041-550-1824 · hwyoo@dodam.ac.kr' FROM Customer WHERE CustomerName = '도담대학교';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '신승호', '학사지원팀 주임 · 041-550-1207 · shshin@dodam.ac.kr' FROM Customer WHERE CustomerName = '도담대학교';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '조현석', '생산기술팀 부장 · 055-280-4410 · hscho@dongjinpm.co.kr' FROM Customer WHERE CustomerName = '동진정밀';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '남궁민', '품질보증팀 과장 · 055-280-4472 · nkmin@dongjinpm.co.kr' FROM Customer WHERE CustomerName = '동진정밀';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '권나연', '품질경영팀 차장 · 043-261-5508 · nykwon@chungsolpharm.co.kr' FROM Customer WHERE CustomerName = '청솔제약';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '서영준', '전산팀 대리 · 043-261-5534 · yjseo@chungsolpharm.co.kr' FROM Customer WHERE CustomerName = '청솔제약';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '황보석진', 'SCM기획팀 팀장 · 02-2186-3390 · sjhwangbo@onnurimart.co.kr' FROM Customer WHERE CustomerName = '온누리마트';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '문지아', 'IT지원팀 과장 · 02-2186-3417 · jamoon@onnurimart.co.kr' FROM Customer WHERE CustomerName = '온누리마트';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '송태경', '설비관리팀 차장 · 052-219-6620 · tksong@hanulenergy.co.kr' FROM Customer WHERE CustomerName = '한울에너지';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '안소율', '에듀테크사업부 팀장 · 02-578-9031 · syahn@mireedu.co.kr' FROM Customer WHERE CustomerName = '미르교육';
INSERT INTO CustomerContact (CustomerID, ContactName, ContactInfo) SELECT CustomerID, '노현빈', '서비스개발팀 매니저 · 02-578-9064 · hbnoh@mireedu.co.kr' FROM Customer WHERE CustomerName = '미르교육';

-- ============================================================
-- 5. Career — 입사 전 경력 (모든 종료일 < 입사일, 같은 직원 경력끼리 겹치지 않음)
-- 신입 입사자는 경력 없음, 비개발 직원 일부는 아직 등록하지 않음
-- ============================================================

INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20110001', '㈜태성씨앤에스', DATE '1996-01-02', DATE '2001-09-30', 'SI사업부 개발팀장', '금융·공공 SI 사업 개발 총괄');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20110001', '㈜새빛아이앤씨', DATE '2001-12-03', DATE '2011-02-28', 'SI사업본부장', 'SI 사업 수주와 수행 조직 총괄');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20110003', '㈜하람소프트', DATE '1999-02-01', DATE '2004-08-31', '백엔드 개발자', 'Java/JSP 기반 보험 계약관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20110003', '㈜그린웨어', DATE '2004-10-01', DATE '2011-02-28', '프로젝트 관리자', '대학 학사 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120001', '㈜바른정보통신', DATE '2000-11-01', DATE '2005-03-31', '백엔드 개발자', 'Java/JSP 기반 통신사 고객관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120001', '㈜한마음소프트', DATE '2005-05-02', DATE '2011-11-30', '프로젝트 관리자', '통신사 고객관리 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120002', '한국지능기술연구원', DATE '2004-01-02', DATE '2006-12-31', '선임연구원', '추천 시스템과 자연어 처리 연구');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120002', '㈜코어브릿지', DATE '2007-02-01', DATE '2012-01-31', '책임연구원', '지능형 검색·추천 과제 기획과 연구 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120004', '㈜성진무역', DATE '2004-05-03', DATE '2007-01-31', '회계 담당', '결산, 세무 신고, 원가 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20120004', '㈜한울물산', DATE '2007-04-02', DATE '2012-06-29', '경영지원팀장', '인사·재무·총무 총괄');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130002', '㈜바른정보통신', DATE '2006-02-01', DATE '2008-12-31', '구매 담당', '외주 계약과 구매 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130002', '㈜한울물산', DATE '2009-01-02', DATE '2013-01-01', '경영지원 담당', '인사·총무 및 급여 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130003', '㈜엔에스디지털', DATE '2004-02-02', DATE '2008-02-29', '백엔드 개발자', 'Java/JSP 기반 금융권 여신 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130003', '㈜에스엠티정보', DATE '2008-04-01', DATE '2013-02-28', '프로젝트 관리자', '카드사 정산 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130006', '㈜바른정보통신', DATE '2003-08-01', DATE '2008-10-31', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20130006', '㈜다올시스템', DATE '2008-12-01', DATE '2013-08-31', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140002', '㈜하람소프트', DATE '2008-02-01', DATE '2011-03-31', '사업관리 담당', '프로젝트 손익·일정 관리와 계약 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140002', '㈜다올시스템', DATE '2011-05-02', DATE '2014-02-28', '사업관리 담당', '프로젝트 손익·일정 관리와 계약 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140003', '㈜브릿지애드', DATE '2007-12-03', DATE '2010-08-31', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140003', '㈜바른정보통신', DATE '2010-11-01', DATE '2014-01-31', '마케팅 담당', 'B2B 마케팅 기획, 전시회·세미나 운영');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140005', '㈜에스엠티정보', DATE '2007-05-01', DATE '2010-08-31', '백엔드 개발자', 'Java/JSP 기반 보험 계약관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140005', '㈜엔에스디지털', DATE '2010-10-01', DATE '2014-05-30', '프로젝트 관리자', '유통 주문관리 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140007', '㈜다올시스템', DATE '2005-07-01', DATE '2009-02-28', '백엔드 개발자', 'Java/JSP 기반 카드사 정산 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20140007', '㈜바른정보통신', DATE '2009-04-01', DATE '2014-07-31', '프로젝트 관리자', '공공기관 민원 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150002', '㈜그린웨어', DATE '2002-10-01', DATE '2007-12-31', '백엔드 개발자', 'Java/JSP 기반 보험 계약관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150002', '㈜아름데이타', DATE '2008-03-03', DATE '2014-11-30', '프로젝트 관리자', '제조 생산관리 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150005', '㈜바른정보통신', DATE '2011-02-01', DATE '2015-01-31', 'DB 개발자', '유통 주문관리 데이터 이관, 통계 쿼리·프로시저 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150007', '㈜다올시스템', DATE '2008-02-01', DATE '2010-06-30', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150007', '㈜바른정보통신', DATE '2010-08-02', DATE '2015-02-28', '마케팅 담당', 'B2B 마케팅 기획, 전시회·세미나 운영');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20150008', '㈜하람소프트', DATE '2011-06-01', DATE '2015-05-31', '백엔드 개발자', 'Java/Spring 기반 병원 원무 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160001', '㈜다올시스템', DATE '2013-01-02', DATE '2015-12-31', '백엔드 개발자', 'Java/Spring 기반 카드사 정산 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160003', '㈜태성씨앤에스', DATE '2013-01-02', DATE '2015-12-31', 'DB 개발자', '대학 학사 데이터 이관, 통계 쿼리·프로시저 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160005', '㈜그린웨어', DATE '2000-01-03', DATE '2005-12-31', '백엔드 개발자', 'Java/JSP 기반 병원 원무 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160005', '㈜하람소프트', DATE '2006-02-01', DATE '2016-01-31', '프로젝트 관리자', '병원 원무 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160006', '㈜아름데이타', DATE '2010-04-01', DATE '2013-03-31', '백엔드 개발자', 'Java/Spring 기반 카드사 정산 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160006', '㈜태성씨앤에스', DATE '2013-05-01', DATE '2016-04-29', '응용 개발자', '제조 생산관리 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160007', '㈜태성씨앤에스', DATE '2012-05-01', DATE '2016-04-30', '웹 퍼블리셔·프론트엔드 개발자', '금융권 여신 웹 화면 퍼블리싱과 jQuery 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160009', '㈜코어브릿지', DATE '2010-06-01', DATE '2012-11-30', '연구원', '자연어 처리·추천 모델 연구');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20160009', '㈜에이아이랩스', DATE '2013-01-02', DATE '2016-06-30', '위촉연구원', '영상 인식 모델 학습과 성능 평가');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170002', '㈜에스엠티정보', DATE '2014-01-02', DATE '2016-12-30', 'DB 개발자', '병원 원무 데이터 이관, 통계 쿼리·프로시저 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170003', '㈜하람소프트', DATE '2006-12-01', DATE '2010-07-31', '백엔드 개발자', 'Java/JSP 기반 카드사 정산 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170003', '㈜한마음소프트', DATE '2010-08-02', DATE '2016-11-30', '프로젝트 관리자', '금융권 여신 구축·운영 사업 수행 관리, 고객 보고');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170005', '㈜하람소프트', DATE '2011-03-01', DATE '2013-03-31', '백엔드 개발자', 'Java/Spring 기반 물류 배송관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170005', '㈜태성씨앤에스', DATE '2013-05-01', DATE '2017-03-01', '응용 개발자', '카드사 정산 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170007', '가온대학교 지능정보연구실', DATE '2014-03-03', DATE '2017-02-27', '연구원', '자연어 처리·추천 모델 연구');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170009', '㈜엔에스디지털', DATE '2010-02-01', DATE '2013-01-31', '웹 퍼블리셔·프론트엔드 개발자', '제조 생산관리 웹 화면 퍼블리싱과 jQuery 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170009', '㈜에스엠티정보', DATE '2013-03-01', DATE '2017-02-28', 'UI 개발자', 'Nexacro 기반 물류 배송관리 업무 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170010', '㈜그린웨어', DATE '2012-06-01', DATE '2014-07-31', 'Android 개발자', '공공기관 민원 Android 앱 개발 및 스토어 배포');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170010', '㈜코어브릿지', DATE '2014-09-01', DATE '2017-06-30', '모바일 앱 개발자', 'Android 네이티브 제조 생산관리 앱 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20170011', '㈜한울물산', DATE '2013-08-01', DATE '2017-07-31', '경영지원 담당', '인사·총무 및 급여 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180001', '㈜이음정보기술', DATE '2011-12-01', DATE '2015-02-28', '백엔드 개발자', 'Java/Spring 기반 제조 생산관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180001', '㈜한마음소프트', DATE '2015-04-01', DATE '2017-12-01', '응용 개발자', '대학 학사 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180004', '㈜한울물산', DATE '2013-03-01', DATE '2015-03-31', '경영지원 담당', '인사·총무 및 급여 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180004', '세광회계법인', DATE '2015-05-01', DATE '2018-03-19', '경영지원 담당', '인사·총무 및 급여 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180005', '㈜코어브릿지', DATE '2014-03-03', DATE '2018-02-28', 'Android 개발자', '공공기관 민원 Android 앱 개발 및 스토어 배포');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180006', '㈜에스엠티정보', DATE '2012-05-01', DATE '2014-12-31', 'QA 엔지니어', '유통 주문관리 통합테스트 수행, 결함 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180006', '㈜엔에스디지털', DATE '2015-02-02', DATE '2018-05-31', '테스트 엔지니어', '보험 계약관리 테스트 자동화 스크립트 작성과 성능 테스트');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180007', '㈜하람소프트', DATE '2017-06-01', DATE '2018-05-31', '웹 퍼블리셔·프론트엔드 개발자', '카드사 정산 웹 화면 퍼블리싱과 React 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180009', '㈜브릿지애드', DATE '2014-07-01', DATE '2018-06-30', '마케팅 담당', 'B2B 마케팅 기획, 전시회·세미나 운영');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180011', '㈜하람소프트', DATE '2013-09-02', DATE '2015-05-31', '웹 퍼블리셔·프론트엔드 개발자', '공공기관 민원 웹 화면 퍼블리싱과 jQuery 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20180011', '㈜아름데이타', DATE '2015-07-01', DATE '2018-09-28', 'UI 개발자', 'Nexacro 기반 공공기관 민원 업무 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190003', '㈜다올시스템', DATE '2015-01-02', DATE '2018-12-19', '사업관리 담당', '프로젝트 손익·일정 관리와 계약 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190005', '가온대학교 지능정보연구실', DATE '2017-04-03', DATE '2019-03-01', '위촉연구원', '영상 인식 모델 학습과 성능 평가');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190007', '㈜새빛아이앤씨', DATE '2008-02-01', DATE '2013-11-30', '백엔드 개발자', 'Java/JSP 기반 보험 계약관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190007', '㈜코어브릿지', DATE '2014-01-02', DATE '2019-02-01', '응용 개발자', '제조 생산관리 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190009', '㈜바른정보통신', DATE '2018-02-01', DATE '2019-01-31', '백엔드 개발자', 'Java/Spring 기반 유통 주문관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190013', '㈜하람소프트', DATE '2009-07-01', DATE '2013-03-31', '백엔드 개발자', 'Java/Spring 기반 공공기관 민원 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190013', '㈜엔에스디지털', DATE '2013-05-01', DATE '2019-07-31', '응용 개발자', '공공기관 민원 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20190015', '㈜바른정보통신', DATE '2018-08-01', DATE '2019-07-31', '백엔드 개발자', 'Java/Spring 기반 통신사 고객관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20200004', '㈜태성씨앤에스', DATE '2017-12-01', DATE '2019-11-30', '백엔드 개발자', 'Java/Spring 기반 제조 생산관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20200006', '㈜다올시스템', DATE '2010-11-01', DATE '2014-07-31', '백엔드 개발자', 'Java/Spring 기반 제조 생산관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20200006', '㈜코어브릿지', DATE '2014-09-01', DATE '2019-11-30', '응용 개발자', '통신사 고객관리 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20200007', '㈜한울물산', DATE '2018-03-01', DATE '2020-02-17', '경영지원 담당', '인사·총무 및 급여 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20200011', '㈜태성씨앤에스', DATE '2019-05-01', DATE '2020-04-30', 'QA 엔지니어', '보험 계약관리 통합테스트 수행, 결함 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210006', '㈜코어브릿지', DATE '2020-01-02', DATE '2020-12-31', '위촉연구원', '영상 인식 모델 학습과 성능 평가');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210008', '㈜이음정보기술', DATE '2019-03-01', DATE '2021-02-16', '백엔드 개발자', 'Java/Spring 기반 대학 학사 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210010', '㈜엔에스디지털', DATE '2009-03-02', DATE '2015-08-31', '백엔드 개발자', 'Java/Spring 기반 물류 배송관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210010', '㈜그린웨어', DATE '2015-10-01', DATE '2021-03-18', '응용 개발자', '유통 주문관리 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210012', '㈜다올시스템', DATE '2018-04-02', DATE '2021-03-31', '사업관리 담당', '프로젝트 손익·일정 관리와 계약 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210014', '㈜에스엠티정보', DATE '2020-06-01', DATE '2021-05-31', '백엔드 개발자', 'Java/Spring 기반 병원 원무 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210016', '㈜하람소프트', DATE '2020-08-03', DATE '2021-07-31', '웹 퍼블리셔·프론트엔드 개발자', '카드사 정산 웹 화면 퍼블리싱과 React 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20210017', '㈜브릿지애드', DATE '2018-10-01', DATE '2021-09-30', '마케팅 담당', 'B2B 마케팅 기획, 전시회·세미나 운영');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20220002', '㈜한마음소프트', DATE '2021-01-04', DATE '2021-12-31', '웹 퍼블리셔·프론트엔드 개발자', '공공기관 민원 웹 화면 퍼블리싱과 React 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20220008', '㈜에스엠티정보', DATE '2019-02-01', DATE '2022-01-20', 'Android 개발자', '유통 주문관리 Android 앱 개발 및 스토어 배포');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20220012', '㈜다올시스템', DATE '2019-04-01', DATE '2022-03-01', '백엔드 개발자', 'Java/Spring 기반 금융권 여신 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20220014', '㈜에스엠티정보', DATE '2021-05-03', DATE '2022-04-30', '웹 퍼블리셔·프론트엔드 개발자', '대학 학사 웹 화면 퍼블리싱과 React 화면 개발');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20230003', '㈜에스엠티정보', DATE '2018-01-02', DATE '2020-01-31', '백엔드 개발자', 'Java/Spring 기반 카드사 정산 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20230003', '㈜하람소프트', DATE '2020-02-03', DATE '2022-12-31', '응용 개발자', '병원 원무 업무 화면·배치 프로그램 개발, 운영 중 장애 대응');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20230007', '㈜새빛아이앤씨', DATE '2019-03-01', DATE '2023-02-28', '백엔드 개발자', 'Java/Spring 기반 공공기관 민원 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20230011', '㈜바른정보통신', DATE '2022-06-01', DATE '2023-05-31', '사업관리 담당', '프로젝트 손익·일정 관리와 계약 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20240005', '㈜다올시스템', DATE '2021-11-01', DATE '2023-10-31', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20240014', '㈜아름데이타', DATE '2023-07-03', DATE '2024-06-17', '백엔드 개발자', 'Java/Spring 기반 물류 배송관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20250005', '㈜아름데이타', DATE '2023-12-01', DATE '2024-11-30', '백엔드 개발자', 'Java/Spring 기반 물류 배송관리 백엔드 개발 및 Oracle 쿼리 작성');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20250009', '㈜바른정보통신', DATE '2024-03-01', DATE '2025-02-28', '영업 담당', 'IT 서비스 영업, 제안서 작성과 고객 관리');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20250013', '㈜에이아이랩스', DATE '2024-05-01', DATE '2025-04-30', '연구원', '자연어 처리·추천 모델 연구');
INSERT INTO Career (EmployeeID, CompanyName, StartDate, EndDate, RoleDescription, WorkDescription) VALUES ('20250015', '㈜이음정보기술', DATE '2024-07-01', DATE '2025-06-30', 'Android 개발자', '제조 생산관리 Android 앱 개발 및 스토어 배포');

-- ============================================================
-- 6. EmployeeSkill — 직원 본인이 등록한 보유 기술
-- 정성우(신입)는 아직 가입 전이라 미등록. 검토중 기술도 요청한 직원에게 연결
-- ============================================================

INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110001', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110001', SkillID FROM Skill WHERE SkillName = 'Power BI';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110001', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110001', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20110003', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120001', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'MATLAB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'SPSS';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120002', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120004', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120004', SkillID FROM Skill WHERE SkillName = '노무 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120004', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120004', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20120004', SkillID FROM Skill WHERE SkillName = '회계 실무';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130002', SkillID FROM Skill WHERE SkillName = 'Canva';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130002', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130002', SkillID FROM Skill WHERE SkillName = '구매 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130002', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130003', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130005', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130005', SkillID FROM Skill WHERE SkillName = 'Power BI';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130005', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130005', SkillID FROM Skill WHERE SkillName = '세무 신고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130005', SkillID FROM Skill WHERE SkillName = '회계 실무';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130006', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130006', SkillID FROM Skill WHERE SkillName = 'HubSpot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130006', SkillID FROM Skill WHERE SkillName = '고객 관계 관리(CRM)';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130006', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20130006', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140002', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140002', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140002', SkillID FROM Skill WHERE SkillName = 'Power BI';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140002', SkillID FROM Skill WHERE SkillName = '계약 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140002', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140003', SkillID FROM Skill WHERE SkillName = 'Canva';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140003', SkillID FROM Skill WHERE SkillName = 'Google Analytics 4';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140003', SkillID FROM Skill WHERE SkillName = 'Photoshop';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140003', SkillID FROM Skill WHERE SkillName = 'Premiere Pro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140003', SkillID FROM Skill WHERE SkillName = '콘텐츠 기획';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140005', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20140007', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150002', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150005', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150007', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150007', SkillID FROM Skill WHERE SkillName = 'HubSpot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150007', SkillID FROM Skill WHERE SkillName = '고객 관계 관리(CRM)';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150007', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150007', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20150008', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160001', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'MS SQL Server';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160003', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160004', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160004', SkillID FROM Skill WHERE SkillName = '급여·4대보험';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160004', SkillID FROM Skill WHERE SkillName = '노무 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160004', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160004', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160005', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160006', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = 'Vue.js';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160007', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = '정부 R&D 과제 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20160009', SkillID FROM Skill WHERE SkillName = '통계 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170002', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170003', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170004', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170005', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'Kubernetes';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'MATLAB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170007', SkillID FROM Skill WHERE SkillName = '통계 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170008', SkillID FROM Skill WHERE SkillName = 'InDesign';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170008', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170008', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170008', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170008', SkillID FROM Skill WHERE SkillName = '제안서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170009', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Flutter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170010', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170011', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170011', SkillID FROM Skill WHERE SkillName = '구매 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170011', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20170011', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'JEUS';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180001', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180002', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180004', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180004', SkillID FROM Skill WHERE SkillName = 'SAP';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180004', SkillID FROM Skill WHERE SkillName = '계약 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180004', SkillID FROM Skill WHERE SkillName = '구매 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180004', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = 'Flutter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = 'Swift';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180005', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180006', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180007', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180009', SkillID FROM Skill WHERE SkillName = 'Illustrator';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180009', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180009', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180009', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180009', SkillID FROM Skill WHERE SkillName = '제안서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = 'UI/UX 설계';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20180011', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190002', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190003', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190003', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190003', SkillID FROM Skill WHERE SkillName = 'Power BI';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190003', SkillID FROM Skill WHERE SkillName = '계약 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'Kubernetes';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'LaTeX';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'MATLAB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190005', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190007', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190009', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190010', SkillID FROM Skill WHERE SkillName = 'UI/UX 설계';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190012', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'JEUS';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190013', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20190015', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200002', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200004', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200005', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200006', SkillID FROM Skill WHERE SkillName = '요구사항 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200007', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200007', SkillID FROM Skill WHERE SkillName = '급여·4대보험';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200007', SkillID FROM Skill WHERE SkillName = '노무 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200007', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200009', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200011', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Android';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200012', SkillID FROM Skill WHERE SkillName = 'Kotlin';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200013', SkillID FROM Skill WHERE SkillName = 'CapCut';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200013', SkillID FROM Skill WHERE SkillName = 'Google Analytics 4';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200013', SkillID FROM Skill WHERE SkillName = 'Photoshop';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200013', SkillID FROM Skill WHERE SkillName = '네이버 검색광고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20200013', SkillID FROM Skill WHERE SkillName = '콘텐츠 기획';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210004', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = 'MATLAB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210006', SkillID FROM Skill WHERE SkillName = '정부 R&D 과제 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'MariaDB';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210008', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Jenkins';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = '시큐어코딩';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210010', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210012', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210012', SkillID FROM Skill WHERE SkillName = '계약 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210012', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210014', SkillID FROM Skill WHERE SkillName = 'Tibero';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210015', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210016', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210017', SkillID FROM Skill WHERE SkillName = '고객 관계 관리(CRM)';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210017', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210017', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20210017', SkillID FROM Skill WHERE SkillName = '제안서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220001', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220002', SkillID FROM Skill WHERE SkillName = 'Vue.js';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220004', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220004', SkillID FROM Skill WHERE SkillName = 'SAP';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220004', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220004', SkillID FROM Skill WHERE SkillName = '회계 실무';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220005', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220005', SkillID FROM Skill WHERE SkillName = 'Flutter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220005', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220005', SkillID FROM Skill WHERE SkillName = 'Swift';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Flutter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220008', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = 'Jupyter Notebook';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = '정부 R&D 과제 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220010', SkillID FROM Skill WHERE SkillName = '특허 명세서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220012', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220014', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220015', SkillID FROM Skill WHERE SkillName = 'After Effects';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220015', SkillID FROM Skill WHERE SkillName = 'Google Analytics 4';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220015', SkillID FROM Skill WHERE SkillName = 'Photoshop';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20220015', SkillID FROM Skill WHERE SkillName = '콘텐츠 기획';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230001', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230001', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230001', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230001', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230003', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230005', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230007', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230009', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230010', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230010', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230010', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230010', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230010', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230011', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230011', SkillID FROM Skill WHERE SkillName = 'SAP';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230011', SkillID FROM Skill WHERE SkillName = '계약 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230011', SkillID FROM Skill WHERE SkillName = '구매 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20230013', SkillID FROM Skill WHERE SkillName = 'Vue.js';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'Nexacro';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240001', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'Linux';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240003', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240005', SkillID FROM Skill WHERE SkillName = 'Illustrator';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240005', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240005', SkillID FROM Skill WHERE SkillName = '문서 작성·보고';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240005', SkillID FROM Skill WHERE SkillName = '제안서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = 'Docker';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = 'LaTeX';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240006', SkillID FROM Skill WHERE SkillName = '통계 분석';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240008', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240008', SkillID FROM Skill WHERE SkillName = '구매 관리';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240008', SkillID FROM Skill WHERE SkillName = '더존 iCUBE';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'MySQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240010', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240012', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240012', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240012', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240012', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240012', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'Redis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20240014', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250002', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250003', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250003', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250003', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250003', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250003', SkillID FROM Skill WHERE SkillName = 'UI/UX 설계';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250005', SkillID FROM Skill WHERE SkillName = '전자정부 표준프레임워크';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250007', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250007', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250007', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250007', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250007', SkillID FROM Skill WHERE SkillName = '데이터 모델링';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250009', SkillID FROM Skill WHERE SkillName = 'Excel 고급';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250009', SkillID FROM Skill WHERE SkillName = '고객 관계 관리(CRM)';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250009', SkillID FROM Skill WHERE SkillName = '공공 입찰 대응';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250009', SkillID FROM Skill WHERE SkillName = '발표';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250010', SkillID FROM Skill WHERE SkillName = 'JMeter';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250010', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250010', SkillID FROM Skill WHERE SkillName = 'Jira';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250010', SkillID FROM Skill WHERE SkillName = 'SQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250010', SkillID FROM Skill WHERE SkillName = 'Selenium';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250012', SkillID FROM Skill WHERE SkillName = 'Android';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250012', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250012', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250012', SkillID FROM Skill WHERE SkillName = 'Kotlin';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = 'PyTorch';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = 'Python';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = 'TensorFlow';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250013', SkillID FROM Skill WHERE SkillName = '특허 명세서 작성';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250015', SkillID FROM Skill WHERE SkillName = 'Android';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250015', SkillID FROM Skill WHERE SkillName = 'Dart';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250015', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250015', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20250015', SkillID FROM Skill WHERE SkillName = 'Kotlin';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'PostgreSQL';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260002', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260004', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260004', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260004', SkillID FROM Skill WHERE SkillName = 'JavaScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260004', SkillID FROM Skill WHERE SkillName = 'React';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260004', SkillID FROM Skill WHERE SkillName = 'TypeScript';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'Git';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'JPA';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'Oracle';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260006', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260009', SkillID FROM Skill WHERE SkillName = 'Java';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260009', SkillID FROM Skill WHERE SkillName = 'MyBatis';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260009', SkillID FROM Skill WHERE SkillName = 'Spring Boot';
INSERT INTO EmployeeSkill (EmployeeID, SkillID) SELECT '20260009', SkillID FROM Skill WHERE SkillName = '자바스크립트';

-- ============================================================
-- 7. Project — 52건 (상태는 저장하지 않고 날짜로 계산, AS-22)
-- 기준일 2026-12-10 상태:
--   수행 중 12건: P2026001, P2026002, P2026003, P2026008, P2026011, P2026012, P2026013, P2026014, P2026015, P2026016, P2026017, P2026018
--   종료 35건: P2024014, P2024016, P2024018, P2024019, P2024021, P2025001, P2025002, P2025003, P2025004, P2025005, P2025006, P2025007, P2025008, P2025009, P2025010, P2025011, P2025012, P2025014, P2025015, P2025016, P2025017, P2025018, P2025019, P2025020, P2025021, P2025022, P2025023, P2025024, P2025025, P2025026, P2026004, P2026005, P2026006, P2026007, P2026010
--   중단 2건: P2025013, P2026009
--   예정 3건: P2027001, P2027002, P2027003
-- ============================================================

-- P2024014 가람시 스마트 민원포털 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2024014', '가람시 스마트 민원포털 구축', CustomerID, DATE '2024-08-01', DATE '2025-03-31', NULL FROM Customer WHERE CustomerName = '가람시청';
-- P2024016 창고관리시스템(WMS) 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2024016', '창고관리시스템(WMS) 고도화', CustomerID, DATE '2024-09-02', DATE '2025-02-28', NULL FROM Customer WHERE CustomerName = '새롬물류';
-- P2024018 도담대학교 차세대 학사정보시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2024018', '도담대학교 차세대 학사정보시스템 구축', CustomerID, DATE '2024-10-02', DATE '2025-08-29', NULL FROM Customer WHERE CustomerName = '도담대학교';
-- P2024019 품질관리(QMS) 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2024019', '품질관리(QMS) 시스템 구축', CustomerID, DATE '2024-11-01', DATE '2025-05-30', NULL FROM Customer WHERE CustomerName = '청솔제약';
-- P2024021 정산 배치 성능 개선 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2024021', '정산 배치 성능 개선', CustomerID, DATE '2024-12-02', DATE '2025-02-28', NULL FROM Customer WHERE CustomerName = '다온커머스';
-- P2025001 한빛캐피탈 정보시스템 운영·유지보수(2025) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025001', '한빛캐피탈 정보시스템 운영·유지보수(2025)', CustomerID, DATE '2025-01-02', DATE '2025-12-31', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2025002 세운저축은행 정보시스템 운영·유지보수(2025) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025002', '세운저축은행 정보시스템 운영·유지보수(2025)', CustomerID, DATE '2025-01-02', DATE '2025-12-31', NULL FROM Customer WHERE CustomerName = '세운저축은행';
-- P2025003 설비 데이터 수집 체계 정보화전략계획(ISP) (컨설팅)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025003', '설비 데이터 수집 체계 정보화전략계획(ISP)', CustomerID, DATE '2025-01-06', DATE '2025-03-28', NULL FROM Customer WHERE CustomerName = '한울에너지';
-- P2025004 구매 발주 시스템 개선 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025004', '구매 발주 시스템 개선', CustomerID, DATE '2025-01-06', DATE '2025-02-28', NULL FROM Customer WHERE CustomerName = '동진정밀';
-- P2025005 판매자센터 상품 등록 개선 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025005', '판매자센터 상품 등록 개선', CustomerID, DATE '2025-01-13', DATE '2025-03-28', NULL FROM Customer WHERE CustomerName = '다온커머스';
-- P2025006 POS 연동 재고관리 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025006', 'POS 연동 재고관리 시스템 구축', CustomerID, DATE '2025-02-03', DATE '2025-07-31', NULL FROM Customer WHERE CustomerName = '온누리마트';
-- P2025007 보상업무 시스템 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025007', '보상업무 시스템 고도화', CustomerID, DATE '2025-03-04', DATE '2025-08-29', NULL FROM Customer WHERE CustomerName = '한결손해보험';
-- P2025008 생산관리(MES) 구축 1단계 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025008', '생산관리(MES) 구축 1단계', CustomerID, DATE '2025-03-04', DATE '2025-09-30', NULL FROM Customer WHERE CustomerName = '동진정밀';
-- P2025009 채권 추심 관리 기능 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025009', '채권 추심 관리 기능 고도화', CustomerID, DATE '2025-03-04', DATE '2025-04-30', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2025010 운송장 출력 모듈 개선 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025010', '운송장 출력 모듈 개선', CustomerID, DATE '2025-03-17', DATE '2025-04-30', NULL FROM Customer WHERE CustomerName = '새롬물류';
-- P2025011 모바일 진료예약 앱 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025011', '모바일 진료예약 앱 구축', CustomerID, DATE '2025-04-01', DATE '2025-09-30', NULL FROM Customer WHERE CustomerName = '누리헬스케어';
-- P2025012 시설물 관리 정보화전략계획(ISP) (컨설팅)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025012', '시설물 관리 정보화전략계획(ISP)', CustomerID, DATE '2025-04-01', DATE '2025-06-30', NULL FROM Customer WHERE CustomerName = '가람시설관리공단';
-- P2025013 학습관리시스템(LMS) 구축 (구축, 2025-08-14 중단)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025013', '학습관리시스템(LMS) 구축', CustomerID, DATE '2025-05-02', DATE '2025-11-28', DATE '2025-08-14' FROM Customer WHERE CustomerName = '미르교육';
-- P2025014 배송관제 대시보드 구축 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025014', '배송관제 대시보드 구축', CustomerID, DATE '2025-06-02', DATE '2025-09-30', NULL FROM Customer WHERE CustomerName = '새롬물류';
-- P2025015 비대면 대출 심사 자동화 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025015', '비대면 대출 심사 자동화', CustomerID, DATE '2025-06-02', DATE '2025-12-31', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2025016 상품 추천 데이터 마트 구축 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025016', '상품 추천 데이터 마트 구축', CustomerID, DATE '2025-07-01', DATE '2025-10-31', NULL FROM Customer WHERE CustomerName = '다온커머스';
-- P2025017 공공데이터 개방 포털 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025017', '공공데이터 개방 포털 고도화', CustomerID, DATE '2025-08-01', DATE '2025-12-19', NULL FROM Customer WHERE CustomerName = '가람시청';
-- P2025018 영업 실적 보고 자동화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025018', '영업 실적 보고 자동화', CustomerID, DATE '2025-08-04', DATE '2025-09-19', NULL FROM Customer WHERE CustomerName = '청솔제약';
-- P2025019 학사정보시스템 안정화·유지보수 (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025019', '학사정보시스템 안정화·유지보수', CustomerID, DATE '2025-09-01', DATE '2026-08-31', NULL FROM Customer WHERE CustomerName = '도담대학교';
-- P2025020 전자결재·문서관리 연계 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025020', '전자결재·문서관리 연계', CustomerID, DATE '2025-09-01', DATE '2025-12-31', NULL FROM Customer WHERE CustomerName = '청솔제약';
-- P2025021 민원 안내 챗봇 시범 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025021', '민원 안내 챗봇 시범 구축', CustomerID, DATE '2025-09-01', DATE '2025-11-28', NULL FROM Customer WHERE CustomerName = '가람시청';
-- P2025022 설비자산관리(EAM) 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025022', '설비자산관리(EAM) 시스템 구축', CustomerID, DATE '2025-10-01', DATE '2026-06-30', NULL FROM Customer WHERE CustomerName = '한울에너지';
-- P2025023 생산관리(MES) 구축 2단계 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025023', '생산관리(MES) 구축 2단계', CustomerID, DATE '2025-10-01', DATE '2026-04-30', NULL FROM Customer WHERE CustomerName = '동진정밀';
-- P2025024 원무·수납 시스템 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025024', '원무·수납 시스템 고도화', CustomerID, DATE '2025-10-13', DATE '2026-01-30', NULL FROM Customer WHERE CustomerName = '누리헬스케어';
-- P2025025 모바일뱅킹 앱 리뉴얼 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025025', '모바일뱅킹 앱 리뉴얼', CustomerID, DATE '2025-11-03', DATE '2026-05-29', NULL FROM Customer WHERE CustomerName = '세운저축은행';
-- P2025026 통합 회원·포인트 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2025026', '통합 회원·포인트 시스템 구축', CustomerID, DATE '2025-12-01', DATE '2026-07-31', NULL FROM Customer WHERE CustomerName = '온누리마트';
-- P2026001 한빛캐피탈 정보시스템 운영·유지보수(2026) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026001', '한빛캐피탈 정보시스템 운영·유지보수(2026)', CustomerID, DATE '2026-01-02', DATE '2026-12-31', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2026002 세운저축은행 정보시스템 운영·유지보수(2026) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026002', '세운저축은행 정보시스템 운영·유지보수(2026)', CustomerID, DATE '2026-01-02', DATE '2026-12-31', NULL FROM Customer WHERE CustomerName = '세운저축은행';
-- P2026003 스마트 민원포털 운영·유지보수(2026) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026003', '스마트 민원포털 운영·유지보수(2026)', CustomerID, DATE '2026-01-02', DATE '2026-12-31', NULL FROM Customer WHERE CustomerName = '가람시청';
-- P2026004 학습관리시스템(LMS) 2차 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026004', '학습관리시스템(LMS) 2차 구축', CustomerID, DATE '2026-01-05', DATE '2026-07-31', NULL FROM Customer WHERE CustomerName = '미르교육';
-- P2026005 차세대 보험금 청구 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026005', '차세대 보험금 청구 시스템 구축', CustomerID, DATE '2026-02-02', DATE '2026-08-31', NULL FROM Customer WHERE CustomerName = '한결손해보험';
-- P2026006 병원 통합예약 플랫폼 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026006', '병원 통합예약 플랫폼 고도화', CustomerID, DATE '2026-02-02', DATE '2026-06-30', NULL FROM Customer WHERE CustomerName = '누리헬스케어';
-- P2026007 WMS 모바일 확장 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026007', 'WMS 모바일 확장', CustomerID, DATE '2026-04-01', DATE '2026-10-30', NULL FROM Customer WHERE CustomerName = '새롬물류';
-- P2026008 시설물 통합관리시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026008', '시설물 통합관리시스템 구축', CustomerID, DATE '2026-06-01', DATE '2027-02-26', NULL FROM Customer WHERE CustomerName = '가람시설관리공단';
-- P2026009 오픈마켓 입점 연동 플랫폼 구축 (구축, 2026-08-14 중단)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026009', '오픈마켓 입점 연동 플랫폼 구축', CustomerID, DATE '2026-05-04', DATE '2026-12-31', DATE '2026-08-14' FROM Customer WHERE CustomerName = '다온커머스';
-- P2026010 품질검사 데이터 분석 시스템 구축 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026010', '품질검사 데이터 분석 시스템 구축', CustomerID, DATE '2026-07-01', DATE '2026-11-20', NULL FROM Customer WHERE CustomerName = '동진정밀';
-- P2026011 품질관리(QMS) 시스템 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026011', '품질관리(QMS) 시스템 고도화', CustomerID, DATE '2026-07-01', DATE '2027-01-29', NULL FROM Customer WHERE CustomerName = '청솔제약';
-- P2026012 여신관리시스템 차세대 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026012', '여신관리시스템 차세대 구축', CustomerID, DATE '2026-08-03', DATE '2027-05-31', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2026013 모바일 학생서비스 앱 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026013', '모바일 학생서비스 앱 구축', CustomerID, DATE '2026-09-01', DATE '2027-02-26', NULL FROM Customer WHERE CustomerName = '도담대학교';
-- P2026014 물류센터 자동발주 시스템 구축 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026014', '물류센터 자동발주 시스템 구축', CustomerID, DATE '2026-09-01', DATE '2027-03-31', NULL FROM Customer WHERE CustomerName = '온누리마트';
-- P2026015 설비자산관리(EAM) 운영·유지보수 (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026015', '설비자산관리(EAM) 운영·유지보수', CustomerID, DATE '2026-07-01', DATE '2027-06-30', NULL FROM Customer WHERE CustomerName = '한울에너지';
-- P2026016 개인정보 보호 강화 진단·개선 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026016', '개인정보 보호 강화 진단·개선', CustomerID, DATE '2026-10-12', DATE '2027-01-29', NULL FROM Customer WHERE CustomerName = '누리헬스케어';
-- P2026017 AI 학습 분석 정보화전략계획(ISP) (컨설팅)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026017', 'AI 학습 분석 정보화전략계획(ISP)', CustomerID, DATE '2026-11-02', DATE '2027-01-29', NULL FROM Customer WHERE CustomerName = '미르교육';
-- P2026018 오픈뱅킹 연계 고도화 (고도화)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2026018', '오픈뱅킹 연계 고도화', CustomerID, DATE '2026-09-14', DATE '2027-02-26', NULL FROM Customer WHERE CustomerName = '세운저축은행';
-- P2027001 한빛캐피탈 정보시스템 운영·유지보수(2027) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2027001', '한빛캐피탈 정보시스템 운영·유지보수(2027)', CustomerID, DATE '2027-01-04', DATE '2027-12-31', NULL FROM Customer WHERE CustomerName = '한빛캐피탈';
-- P2027002 오픈마켓 입점 연동 플랫폼 재착수 (구축)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2027002', '오픈마켓 입점 연동 플랫폼 재착수', CustomerID, DATE '2027-02-01', DATE '2027-07-30', NULL FROM Customer WHERE CustomerName = '다온커머스';
-- P2027003 스마트 민원포털 운영·유지보수(2027) (운영·유지보수)
INSERT INTO Project (ProjectID, ProjectName, CustomerID, StartDate, EndDate, SuspendDate) SELECT 'P2027003', '스마트 민원포털 운영·유지보수(2027)', CustomerID, DATE '2027-01-04', DATE '2027-12-31', NULL FROM Customer WHERE CustomerName = '가람시청';

-- ============================================================
-- 8. Participation — 직원·프로젝트마다 1건 (투입이 1건 이상 있는 참여만, DAR-020)
-- ============================================================

INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170003', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170004', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210014', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220012', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230001', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230003', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230010', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240001', 'P2024014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190012', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200002', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230009', 'P2024016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20130003', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150008', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170005', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180001', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180007', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180011', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190009', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190010', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200011', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210014', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210015', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220002', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240003', 'P2024018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150002', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160001', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190002', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190015', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230005', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230013', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250002', 'P2024019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2024021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2024021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2024021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220001', 'P2024021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240010', 'P2024021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180002', 'P2025001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2025001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230003', 'P2025001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240014', 'P2025001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150008', 'P2025002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160003', 'P2025002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2025002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2025003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180005', 'P2025003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220014', 'P2025003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160005', 'P2025004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220008', 'P2025004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250003', 'P2025004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2025005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190012', 'P2025005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2025005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240012', 'P2025005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140005', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160001', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170002', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170009', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210016', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220001', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220014', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250003', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250005', 'P2025006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140007', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230001', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230009', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240012', 'P2025007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160005', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170004', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190012', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210016', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240010', 'P2025008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180006', 'P2025009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2025009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200002', 'P2025009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2025009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2025010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220008', 'P2025010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250007', 'P2025010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200012', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220005', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220008', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220012', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250010', 'P2025011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140005', 'P2025012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180005', 'P2025012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2025012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160001', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190015', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200002', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230013', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240001', 'P2025013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150002', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190002', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230010', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250007', 'P2025014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170002', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170003', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190015', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240003', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250002', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250005', 'P2025015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2025016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180001', 'P2025016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2025016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220001', 'P2025016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2025016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140005', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170009', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190010', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210014', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230001', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230013', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240001', 'P2025017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180005', 'P2025018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200011', 'P2025018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220014', 'P2025018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250012', 'P2025018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2025019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190009', 'P2025019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2025019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230009', 'P2025019');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20130003', 'P2025020');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160001', 'P2025020');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2025020');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200011', 'P2025020');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2025020');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2025021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170005', 'P2025021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180007', 'P2025021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220002', 'P2025021');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150002', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170005', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180005', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180007', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190002', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200011', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220012', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220014', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230010', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240012', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250003', 'P2025022');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160005', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170004', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180011', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210015', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210016', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220002', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240010', 'P2025023');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250010', 'P2025024');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140007', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180001', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180002', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200012', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220005', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220008', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230001', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250012', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250015', 'P2025025');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170009', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210016', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220001', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250005', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260002', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260004', 'P2025026');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2026001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230003', 'P2026001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240003', 'P2026001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240014', 'P2026001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2026002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190015', 'P2026002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2026002');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190010', 'P2026003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2026003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230013', 'P2026003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240001', 'P2026003');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150008', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190002', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210014', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250002', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250007', 'P2026004');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20120001', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160003', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170002', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250010', 'P2026005');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160003', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170003', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180006', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200012', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220005', 'P2026006');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180011', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230010', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240010', 'P2026007');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140005', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160003', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170005', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180005', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180006', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220005', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220008', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220014', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250002', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250012', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250015', 'P2026008');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20130003', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180001', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180002', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220002', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220012', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240012', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250003', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260006', 'P2026009');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210015', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260002', 'P2026010');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150002', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170009', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180007', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190002', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200011', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210016', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250005', 'P2026011');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150008', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170002', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170003', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170005', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180002', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190009', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210002', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220012', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240012', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250007', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260004', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260009', 'P2026012');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180001', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190007', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210015', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230009', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260006', 'P2026013');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20130003', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200004', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210008', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210010', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220001', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20220002', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230007', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240010', 'P2026014');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150002', 'P2026015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200012', 'P2026015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210014', 'P2026015');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20150005', 'P2026016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160005', 'P2026016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200009', 'P2026016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20250010', 'P2026016');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140007', 'P2026017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160007', 'P2026017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200005', 'P2026017');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20140007', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20160006', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20170010', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20180011', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20210004', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230001', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20260002', 'P2026018');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190015', 'P2027001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20200006', 'P2027001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20230003', 'P2027001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20240003', 'P2027001');
INSERT INTO Participation (EmployeeID, ProjectID) VALUES ('20190013', 'P2027002');

-- ============================================================
-- 9. Assignment — 직무·기간별 투입
-- 같은 사람이 직무를 바꾸면 기존 투입을 끝내고 새로 등록 (예: 분석가 → 설계자 → 프로그래머, AS-31)
-- PL이 초반 분석가를 겸하는 경우 기간이 겹침 (직무가 다르면 허용, AS-07)
-- 중단된 프로젝트는 중단일 기준으로 정리된 상태 (AS-30)
-- ============================================================

-- P2024014 가람시 스마트 민원포털 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170003', 'P2024014', 'PM', DATE '2024-08-01', DATE '2025-03-31') /* 김현주 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2024014', 'PL', DATE '2024-08-01', DATE '2025-03-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2024014', '분석가', DATE '2024-08-01', DATE '2024-09-27') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2024014', '분석가', DATE '2024-08-01', DATE '2024-09-27') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2024014', '설계자', DATE '2024-09-02', DATE '2024-10-25') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230003', 'P2024014', '설계자', DATE '2024-09-02', DATE '2024-11-15') /* 유진호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170004', 'P2024014', '프로그래머', DATE '2024-09-30', DATE '2025-03-31') /* 강현우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2024014', '설계자', DATE '2024-09-30', DATE '2024-11-15') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240001', 'P2024014', '프로그래머', DATE '2024-09-30', DATE '2025-03-31') /* 강예린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2024014', '프로그래머', DATE '2024-10-14', DATE '2025-03-31') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2024014', '프로그래머', DATE '2024-10-14', DATE '2025-03-14') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2024014', '프로그래머', DATE '2024-10-28', DATE '2025-03-14') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2024014', '프로그래머', DATE '2024-11-18', DATE '2025-03-31') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230001', 'P2024014', '테스터', DATE '2025-01-06', DATE '2025-03-31') /* 신유진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230010', 'P2024014', '테스터', DATE '2025-01-20', DATE '2025-03-31') /* 박서연 */;
-- P2024016 창고관리시스템(WMS) 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2024016', 'PM', DATE '2024-09-02', DATE '2025-02-28') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2024016', 'PL', DATE '2024-09-02', DATE '2025-02-28') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2024016', '설계자', DATE '2024-09-02', DATE '2024-10-25') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2024016', '프로그래머', DATE '2024-09-30', DATE '2025-02-28') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200002', 'P2024016', '프로그래머', DATE '2024-10-14', DATE '2025-02-28') /* 문현서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230009', 'P2024016', '프로그래머', DATE '2024-10-21', DATE '2025-02-14') /* 서준혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2024016', '프로그래머', DATE '2024-10-28', DATE '2025-02-28') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190012', 'P2024016', '테스터', DATE '2025-01-06', DATE '2025-02-28') /* 진수현 */;
-- P2024018 도담대학교 차세대 학사정보시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20130003', 'P2024018', 'PM', DATE '2024-10-02', DATE '2025-08-29') /* 이정훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150008', 'P2024018', '분석가', DATE '2024-10-02', DATE '2024-12-20') /* 조성민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2024018', '분석가', DATE '2024-10-02', DATE '2024-12-20') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2024018', 'PL', DATE '2024-10-02', DATE '2025-08-29') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2024018', '분석가', DATE '2024-10-02', DATE '2024-12-06') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2024018', '설계자', DATE '2024-11-11', DATE '2025-01-31') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2024018', '설계자', DATE '2024-11-11', DATE '2025-02-28') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2024018', '설계자', DATE '2024-12-23', DATE '2025-02-28') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190009', 'P2024018', '프로그래머', DATE '2024-12-30', DATE '2025-08-29') /* 신재혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2024018', '프로그래머', DATE '2024-12-30', DATE '2025-08-29') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2024018', '프로그래머', DATE '2025-01-13', DATE '2025-08-29') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240003', 'P2024018', '프로그래머', DATE '2025-01-13', DATE '2025-08-08') /* 이도윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2024018', '프로그래머', DATE '2025-01-31', DATE '2025-08-29') /* 이지수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2024018', '프로그래머', DATE '2025-02-03', DATE '2025-08-08') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190010', 'P2024018', '프로그래머', DATE '2025-02-17', DATE '2025-07-25') /* 정다혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2024018', '프로그래머', DATE '2025-03-04', DATE '2025-08-29') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210015', 'P2024018', '테스터', DATE '2025-05-07', DATE '2025-08-29') /* 황수빈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200011', 'P2024018', '테스터', DATE '2025-05-26', DATE '2025-08-29') /* 조예진 */;
-- P2024019 품질관리(QMS) 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150002', 'P2024019', 'PM', DATE '2024-11-01', DATE '2025-05-30') /* 정재원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2024019', 'PL', DATE '2024-11-01', DATE '2025-05-30') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2024019', '분석가', DATE '2024-11-01', DATE '2024-12-13') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2024019', '분석가', DATE '2024-11-01', DATE '2024-12-20') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2024019', '분석가', DATE '2024-11-01', DATE '2024-12-20') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160001', 'P2024019', '설계자', DATE '2024-12-02', DATE '2025-01-31') /* 배성호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2024019', '설계자', DATE '2024-12-23', DATE '2025-01-31') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230005', 'P2024019', '프로그래머', DATE '2024-12-23', DATE '2025-05-30') /* 홍민기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230013', 'P2024019', '프로그래머', DATE '2024-12-23', DATE '2025-05-30') /* 정유나 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190015', 'P2024019', '프로그래머', DATE '2025-01-06', DATE '2025-05-16') /* 류승우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2024019', '프로그래머', DATE '2025-02-03', DATE '2025-05-30') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250002', 'P2024019', '테스터', DATE '2025-03-17', DATE '2025-05-30') /* 송하린 */;
-- P2024021 정산 배치 성능 개선
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2024021', 'PM', DATE '2024-12-02', DATE '2025-02-28') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2024021', '설계자', DATE '2024-12-02', DATE '2024-12-27') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2024021', '프로그래머', DATE '2024-12-16', DATE '2025-02-28') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240010', 'P2024021', '프로그래머', DATE '2024-12-23', DATE '2025-02-28') /* 한도현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2024021', '프로그래머', DATE '2024-12-30', DATE '2025-02-28') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220001', 'P2024021', '테스터', DATE '2025-02-03', DATE '2025-02-28') /* 고은지 */;
-- P2025001 한빛캐피탈 정보시스템 운영·유지보수(2025)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180002', 'P2025001', '프로그래머', DATE '2025-01-02', DATE '2025-12-31') /* 임동현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2025001', 'PM', DATE '2025-01-02', DATE '2025-12-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230003', 'P2025001', '프로그래머', DATE '2025-01-02', DATE '2025-12-31') /* 유진호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240014', 'P2025001', '프로그래머', DATE '2025-01-02', DATE '2025-12-31') /* 최현우 */;
-- P2025002 세운저축은행 정보시스템 운영·유지보수(2025)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150008', 'P2025002', '프로그래머', DATE '2025-01-02', DATE '2025-12-31') /* 조성민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160003', 'P2025002', '프로그래머', DATE '2025-01-02', DATE '2025-12-31') /* 신혜원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2025002', 'PM', DATE '2025-01-02', DATE '2025-12-31') /* 송기훈 */;
-- P2025003 설비 데이터 수집 체계 정보화전략계획(ISP)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2025003', 'PM', DATE '2025-01-06', DATE '2025-03-28') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025003', '설계자', DATE '2025-01-06', DATE '2025-03-28') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220014', 'P2025003', '분석가', DATE '2025-01-06', DATE '2025-03-28') /* 전민영 */;
-- P2025004 구매 발주 시스템 개선
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160005', 'P2025004', 'PM', DATE '2025-01-06', DATE '2025-02-28') /* 윤상철 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025004', '프로그래머', DATE '2025-01-06', DATE '2025-02-28') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250003', 'P2025004', '프로그래머', DATE '2025-01-20', DATE '2025-02-28') /* 윤채원 */;
-- P2025005 판매자센터 상품 등록 개선
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2025005', 'PM', DATE '2025-01-13', DATE '2025-03-28') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2025005', '프로그래머', DATE '2025-01-13', DATE '2025-03-28') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240012', 'P2025005', '프로그래머', DATE '2025-01-31', DATE '2025-03-28') /* 오수아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190012', 'P2025005', '테스터', DATE '2025-03-10', DATE '2025-03-28') /* 진수현 */;
-- P2025006 POS 연동 재고관리 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140005', 'P2025006', 'PM', DATE '2025-02-03', DATE '2025-07-31') /* 최영미 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2025006', '분석가', DATE '2025-02-03', DATE '2025-03-14') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170009', 'P2025006', 'PL', DATE '2025-02-03', DATE '2025-07-31') /* 강은정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210016', 'P2025006', '분석가', DATE '2025-02-03', DATE '2025-03-14') /* 백지민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160001', 'P2025006', '설계자', DATE '2025-02-24', DATE '2025-04-18') /* 배성호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2025006', '설계자', DATE '2025-03-17', DATE '2025-04-18') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250003', 'P2025006', '프로그래머', DATE '2025-03-24', DATE '2025-07-31') /* 윤채원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250005', 'P2025006', '프로그래머', DATE '2025-03-24', DATE '2025-07-31') /* 조민재 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220014', 'P2025006', '프로그래머', DATE '2025-03-31', DATE '2025-07-18') /* 전민영 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2025006', '프로그래머', DATE '2025-04-21', DATE '2025-07-31') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220001', 'P2025006', '테스터', DATE '2025-06-02', DATE '2025-07-31') /* 고은지 */;
-- P2025007 보상업무 시스템 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140007', 'P2025007', 'PM', DATE '2025-03-04', DATE '2025-08-29') /* 한동욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2025007', '설계자', DATE '2025-03-04', DATE '2025-04-25') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2025007', 'PL', DATE '2025-03-04', DATE '2025-08-29') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2025007', '프로그래머', DATE '2025-03-31', DATE '2025-08-29') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240012', 'P2025007', '프로그래머', DATE '2025-04-14', DATE '2025-08-29') /* 오수아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230009', 'P2025007', '프로그래머', DATE '2025-04-21', DATE '2025-08-14') /* 서준혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2025007', '프로그래머', DATE '2025-04-28', DATE '2025-08-29') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230001', 'P2025007', '테스터', DATE '2025-07-07', DATE '2025-08-29') /* 신유진 */;
-- P2025008 생산관리(MES) 구축 1단계
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160005', 'P2025008', 'PM', DATE '2025-03-04', DATE '2025-09-30') /* 윤상철 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2025008', 'PL', DATE '2025-03-04', DATE '2025-09-30') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025008', '분석가', DATE '2025-03-04', DATE '2025-04-25') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2025008', '분석가', DATE '2025-03-04', DATE '2025-04-25') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2025008', '설계자', DATE '2025-03-31', DATE '2025-06-05') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2025008', '설계자', DATE '2025-04-28', DATE '2025-06-05') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210016', 'P2025008', '프로그래머', DATE '2025-04-28', DATE '2025-09-30') /* 백지민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240010', 'P2025008', '프로그래머', DATE '2025-04-28', DATE '2025-09-30') /* 한도현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170004', 'P2025008', '프로그래머', DATE '2025-05-12', DATE '2025-09-30') /* 강현우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2025008', '프로그래머', DATE '2025-05-12', DATE '2025-09-19') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2025008', '프로그래머', DATE '2025-06-09', DATE '2025-09-30') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190012', 'P2025008', '테스터', DATE '2025-07-21', DATE '2025-09-30') /* 진수현 */;
-- P2025009 채권 추심 관리 기능 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2025009', 'PM', DATE '2025-03-04', DATE '2025-04-30') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200002', 'P2025009', '프로그래머', DATE '2025-03-04', DATE '2025-04-30') /* 문현서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2025009', '프로그래머', DATE '2025-03-17', DATE '2025-04-30') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180006', 'P2025009', '테스터', DATE '2025-04-14', DATE '2025-04-30') /* 안수진 */;
-- P2025010 운송장 출력 모듈 개선
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2025010', 'PM', DATE '2025-03-17', DATE '2025-04-30') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025010', '프로그래머', DATE '2025-03-17', DATE '2025-04-30') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250007', 'P2025010', '프로그래머', DATE '2025-03-24', DATE '2025-04-30') /* 안태민 */;
-- P2025011 모바일 진료예약 앱 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2025011', 'PM', DATE '2025-04-01', DATE '2025-09-30') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2025011', '분석가', DATE '2025-04-01', DATE '2025-05-16') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2025011', '분석가', DATE '2025-04-01', DATE '2025-05-16') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2025011', '설계자', DATE '2025-04-28', DATE '2025-06-20') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220005', 'P2025011', '프로그래머', DATE '2025-05-19', DATE '2025-09-30') /* 남윤아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025011', '프로그래머', DATE '2025-05-19', DATE '2025-09-30') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2025011', '설계자', DATE '2025-05-19', DATE '2025-06-20') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200012', 'P2025011', '프로그래머', DATE '2025-05-26', DATE '2025-09-19') /* 권태윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2025011', '프로그래머', DATE '2025-06-23', DATE '2025-09-30') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250010', 'P2025011', '테스터', DATE '2025-07-28', DATE '2025-09-30') /* 임하은 */;
-- P2025012 시설물 관리 정보화전략계획(ISP)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140005', 'P2025012', 'PM', DATE '2025-04-01', DATE '2025-06-30') /* 최영미 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025012', '분석가', DATE '2025-04-01', DATE '2025-04-25') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2025012', '분석가', DATE '2025-04-01', DATE '2025-06-30') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025012', '설계자', DATE '2025-04-28', DATE '2025-06-30') /* 이재욱 */;
-- P2025013 학습관리시스템(LMS) 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2025013', 'PM', DATE '2025-05-02', DATE '2025-08-14') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160001', 'P2025013', 'PL', DATE '2025-05-02', DATE '2025-08-14') /* 배성호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200002', 'P2025013', '분석가', DATE '2025-05-02', DATE '2025-05-23') /* 문현서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025013', '분석가', DATE '2025-05-02', DATE '2025-06-20') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200002', 'P2025013', '프로그래머', DATE '2025-05-26', DATE '2025-08-14') /* 문현서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190015', 'P2025013', '설계자', DATE '2025-06-02', DATE '2025-08-01') /* 류승우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2025013', '프로그래머', DATE '2025-06-23', DATE '2025-08-14') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240001', 'P2025013', '프로그래머', DATE '2025-06-23', DATE '2025-08-14') /* 강예린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2025013', '프로그래머', DATE '2025-07-07', DATE '2025-08-14') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230013', 'P2025013', '프로그래머', DATE '2025-07-07', DATE '2025-08-14') /* 정유나 */;
-- P2025014 배송관제 대시보드 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150002', 'P2025014', 'PM', DATE '2025-06-02', DATE '2025-09-30') /* 정재원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2025014', '설계자', DATE '2025-06-02', DATE '2025-07-04') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2025014', 'PL', DATE '2025-06-02', DATE '2025-09-30') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250007', 'P2025014', '프로그래머', DATE '2025-06-23', DATE '2025-09-30') /* 안태민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2025014', '프로그래머', DATE '2025-06-30', DATE '2025-09-30') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2025014', '프로그래머', DATE '2025-07-07', DATE '2025-09-30') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230010', 'P2025014', '테스터', DATE '2025-08-25', DATE '2025-09-30') /* 박서연 */;
-- P2025015 비대면 대출 심사 자동화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170003', 'P2025015', 'PM', DATE '2025-06-02', DATE '2025-12-31') /* 김현주 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2025015', 'PL', DATE '2025-06-02', DATE '2025-12-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2025015', '분석가', DATE '2025-06-02', DATE '2025-07-11') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2025015', '분석가', DATE '2025-06-30', DATE '2025-08-14') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025015', '설계자', DATE '2025-06-30', DATE '2025-09-05') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2025015', '프로그래머', DATE '2025-07-28', DATE '2025-12-31') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2025015', '설계자', DATE '2025-08-11', DATE '2025-09-19') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190015', 'P2025015', '프로그래머', DATE '2025-08-11', DATE '2025-12-31') /* 류승우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240003', 'P2025015', '프로그래머', DATE '2025-08-11', DATE '2025-12-31') /* 이도윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250005', 'P2025015', '프로그래머', DATE '2025-08-11', DATE '2025-12-19') /* 조민재 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2025015', '설계자', DATE '2025-08-18', DATE '2025-09-19') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2025015', '프로그래머', DATE '2025-09-22', DATE '2025-12-31') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2025015', '프로그래머', DATE '2025-09-22', DATE '2025-12-19') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250002', 'P2025015', '테스터', DATE '2025-10-20', DATE '2025-12-31') /* 송하린 */;
-- P2025016 상품 추천 데이터 마트 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2025016', 'PM', DATE '2025-07-01', DATE '2025-10-31') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2025016', '프로그래머', DATE '2025-08-11', DATE '2025-10-31') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2025016', '프로그래머', DATE '2025-08-18', DATE '2025-10-31') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2025016', '프로그래머', DATE '2025-08-18', DATE '2025-10-31') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220001', 'P2025016', '테스터', DATE '2025-09-29', DATE '2025-10-31') /* 고은지 */;
-- P2025017 공공데이터 개방 포털 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140005', 'P2025017', 'PM', DATE '2025-08-01', DATE '2025-12-19') /* 최영미 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170009', 'P2025017', 'PL', DATE '2025-08-01', DATE '2025-12-19') /* 강은정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190010', 'P2025017', '설계자', DATE '2025-08-01', DATE '2025-09-12') /* 정다혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240001', 'P2025017', '프로그래머', DATE '2025-08-25', DATE '2025-12-19') /* 강예린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2025017', '프로그래머', DATE '2025-09-01', DATE '2025-12-19') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230013', 'P2025017', '프로그래머', DATE '2025-09-08', DATE '2025-12-12') /* 정유나 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190010', 'P2025017', '프로그래머', DATE '2025-09-15', DATE '2025-12-19') /* 정다혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230001', 'P2025017', '테스터', DATE '2025-11-10', DATE '2025-12-19') /* 신유진 */;
-- P2025018 영업 실적 보고 자동화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025018', 'PM', DATE '2025-08-04', DATE '2025-09-19') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220014', 'P2025018', '프로그래머', DATE '2025-08-04', DATE '2025-09-19') /* 전민영 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250012', 'P2025018', '프로그래머', DATE '2025-08-11', DATE '2025-09-19') /* 장준서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200011', 'P2025018', '테스터', DATE '2025-09-08', DATE '2025-09-19') /* 조예진 */;
-- P2025019 학사정보시스템 안정화·유지보수
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2025019', 'PM', DATE '2025-09-01', DATE '2026-08-31') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190009', 'P2025019', '프로그래머', DATE '2025-09-01', DATE '2026-08-31') /* 신재혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2025019', '프로그래머', DATE '2025-09-01', DATE '2026-08-31') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230009', 'P2025019', '프로그래머', DATE '2025-09-01', DATE '2026-08-31') /* 서준혁 */;
-- P2025020 전자결재·문서관리 연계
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20130003', 'P2025020', 'PM', DATE '2025-09-01', DATE '2025-12-31') /* 이정훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160001', 'P2025020', '설계자', DATE '2025-09-01', DATE '2025-10-02') /* 배성호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2025020', '프로그래머', DATE '2025-09-22', DATE '2025-12-31') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2025020', '프로그래머', DATE '2025-09-29', DATE '2025-12-31') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160001', 'P2025020', '프로그래머', DATE '2025-10-10', DATE '2025-12-31') /* 배성호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200011', 'P2025020', '테스터', DATE '2025-12-01', DATE '2025-12-31') /* 조예진 */;
-- P2025021 민원 안내 챗봇 시범 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2025021', 'PM', DATE '2025-09-01', DATE '2025-11-28') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2025021', '분석가', DATE '2025-09-01', DATE '2025-09-19') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2025021', '설계자', DATE '2025-09-01', DATE '2025-10-10') /* 이지수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2025021', '설계자', DATE '2025-09-15', DATE '2025-10-10') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2025021', '프로그래머', DATE '2025-10-13', DATE '2025-11-28') /* 이지수 */;
-- P2025022 설비자산관리(EAM) 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150002', 'P2025022', 'PM', DATE '2025-10-01', DATE '2026-06-30') /* 정재원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2025022', '분석가', DATE '2025-10-01', DATE '2025-12-05') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025022', 'PL', DATE '2025-10-01', DATE '2026-06-30') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2025022', '분석가', DATE '2025-10-01', DATE '2025-11-21') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2025022', '분석가', DATE '2025-10-01', DATE '2025-12-05') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2025022', '설계자', DATE '2025-11-03', DATE '2026-01-30') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2025022', '설계자', DATE '2025-11-03', DATE '2026-01-02') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2025022', '설계자', DATE '2025-12-08', DATE '2026-01-30') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2025022', '프로그래머', DATE '2025-12-08', DATE '2026-06-30') /* 이지수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250003', 'P2025022', '프로그래머', DATE '2025-12-08', DATE '2026-06-30') /* 윤채원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220014', 'P2025022', '프로그래머', DATE '2025-12-22', DATE '2026-06-30') /* 전민영 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240012', 'P2025022', '프로그래머', DATE '2025-12-22', DATE '2026-06-12') /* 오수아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2025022', '프로그래머', DATE '2026-01-05', DATE '2026-06-12') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2025022', '프로그래머', DATE '2026-02-02', DATE '2026-06-30') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200011', 'P2025022', '테스터', DATE '2026-03-30', DATE '2026-06-30') /* 조예진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230010', 'P2025022', '테스터', DATE '2026-04-13', DATE '2026-06-30') /* 박서연 */;
-- P2025023 생산관리(MES) 구축 2단계
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160005', 'P2025023', 'PM', DATE '2025-10-01', DATE '2026-04-30') /* 윤상철 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170004', 'P2025023', '분석가', DATE '2025-10-01', DATE '2025-11-21') /* 강현우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2025023', 'PL', DATE '2025-10-01', DATE '2026-04-30') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2025023', '분석가', DATE '2025-10-01', DATE '2025-11-07') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025023', '분석가', DATE '2025-10-01', DATE '2025-11-21') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210016', 'P2025023', '설계자', DATE '2025-10-27', DATE '2026-01-02') /* 백지민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170004', 'P2025023', '설계자', DATE '2025-11-24', DATE '2026-01-02') /* 강현우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2025023', '프로그래머', DATE '2025-11-24', DATE '2026-04-30') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240010', 'P2025023', '프로그래머', DATE '2025-11-24', DATE '2026-04-30') /* 한도현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2025023', '프로그래머', DATE '2025-12-08', DATE '2026-04-30') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2025023', '프로그래머', DATE '2025-12-08', DATE '2026-04-17') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170004', 'P2025023', '프로그래머', DATE '2026-01-05', DATE '2026-04-30') /* 강현우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210015', 'P2025023', '테스터', DATE '2026-02-19', DATE '2026-04-30') /* 황수빈 */;
-- P2025024 원무·수납 시스템 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2025024', 'PM', DATE '2025-10-13', DATE '2026-01-30') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2025024', 'PL', DATE '2025-10-13', DATE '2026-01-30') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2025024', '설계자', DATE '2025-10-13', DATE '2025-11-14') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2025024', '프로그래머', DATE '2025-11-03', DATE '2026-01-30') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2025024', '프로그래머', DATE '2025-11-10', DATE '2026-01-30') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2025024', '프로그래머', DATE '2025-11-17', DATE '2026-01-30') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250010', 'P2025024', '테스터', DATE '2025-12-29', DATE '2026-01-30') /* 임하은 */;
-- P2025025 모바일뱅킹 앱 리뉴얼
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140007', 'P2025025', 'PM', DATE '2025-11-03', DATE '2026-05-29') /* 한동욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2025025', 'PL', DATE '2025-11-03', DATE '2026-05-29') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2025025', '분석가', DATE '2025-11-03', DATE '2025-12-12') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220005', 'P2025025', '분석가', DATE '2025-11-03', DATE '2025-12-19') /* 남윤아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025025', '분석가', DATE '2025-11-03', DATE '2025-12-19') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200012', 'P2025025', '설계자', DATE '2025-12-01', DATE '2026-01-30') /* 권태윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025025', '설계자', DATE '2025-12-22', DATE '2026-01-30') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250012', 'P2025025', '프로그래머', DATE '2025-12-29', DATE '2026-05-29') /* 장준서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250015', 'P2025025', '프로그래머', DATE '2025-12-29', DATE '2026-05-29') /* 이예준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180002', 'P2025025', '프로그래머', DATE '2026-01-05', DATE '2026-05-29') /* 임동현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2025025', '프로그래머', DATE '2026-01-05', DATE '2026-05-15') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2025025', '프로그래머', DATE '2026-02-02', DATE '2026-05-29') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230001', 'P2025025', '테스터', DATE '2026-03-23', DATE '2026-05-29') /* 신유진 */;
-- P2025026 통합 회원·포인트 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2025026', 'PM', DATE '2025-12-01', DATE '2026-07-31') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025026', '분석가', DATE '2025-12-01', DATE '2026-01-30') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170009', 'P2025026', 'PL', DATE '2025-12-29', DATE '2026-07-31') /* 강은정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2025026', '설계자', DATE '2026-01-05', DATE '2026-03-20') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025026', '설계자', DATE '2026-02-02', DATE '2026-03-20') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210016', 'P2025026', '프로그래머', DATE '2026-02-02', DATE '2026-07-31') /* 백지민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250005', 'P2025026', '프로그래머', DATE '2026-02-02', DATE '2026-07-31') /* 조민재 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260002', 'P2025026', '프로그래머', DATE '2026-02-19', DATE '2026-07-17') /* 권지호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260004', 'P2025026', '프로그래머', DATE '2026-02-19', DATE '2026-07-31') /* 황민서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2025026', '프로그래머', DATE '2026-03-23', DATE '2026-07-31') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220001', 'P2025026', '테스터', DATE '2026-05-11', DATE '2026-07-31') /* 고은지 */;
-- P2026001 한빛캐피탈 정보시스템 운영·유지보수(2026)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2026001', 'PM', DATE '2026-01-02', DATE '2026-12-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230003', 'P2026001', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 유진호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240003', 'P2026001', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 이도윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240014', 'P2026001', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 최현우 */;
-- P2026002 세운저축은행 정보시스템 운영·유지보수(2026)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026002', 'PM', DATE '2026-01-02', DATE '2026-12-31') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190015', 'P2026002', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 류승우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2026002', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 김지훈 */;
-- P2026003 스마트 민원포털 운영·유지보수(2026)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190010', 'P2026003', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 정다혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2026003', 'PM', DATE '2026-01-02', DATE '2026-12-31') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230013', 'P2026003', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 정유나 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240001', 'P2026003', '프로그래머', DATE '2026-01-02', DATE '2026-12-31') /* 강예린 */;
-- P2026004 학습관리시스템(LMS) 2차 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150008', 'P2026004', 'PM', DATE '2026-01-05', DATE '2026-07-31') /* 조성민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026004', '분석가', DATE '2026-01-05', DATE '2026-02-20') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2026004', '분석가', DATE '2026-01-05', DATE '2026-02-20') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2026004', '설계자', DATE '2026-02-02', DATE '2026-04-03') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2026004', '설계자', DATE '2026-02-23', DATE '2026-04-03') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2026004', '프로그래머', DATE '2026-03-03', DATE '2026-07-31') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250007', 'P2026004', '프로그래머', DATE '2026-03-03', DATE '2026-07-31') /* 안태민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2026004', '프로그래머', DATE '2026-03-09', DATE '2026-07-17') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2026004', '프로그래머', DATE '2026-04-06', DATE '2026-07-31') /* 오승민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250002', 'P2026004', '테스터', DATE '2026-05-26', DATE '2026-07-31') /* 송하린 */;
-- P2026005 차세대 보험금 청구 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20120001', 'P2026005', 'PM', DATE '2026-02-02', DATE '2026-08-31') /* 박성진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2026005', 'PL', DATE '2026-02-02', DATE '2026-08-31') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2026005', '분석가', DATE '2026-02-02', DATE '2026-03-13') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160003', 'P2026005', '분석가', DATE '2026-02-02', DATE '2026-03-20') /* 신혜원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2026005', '분석가', DATE '2026-02-02', DATE '2026-03-20') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026005', '설계자', DATE '2026-03-03', DATE '2026-04-17') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026005', '설계자', DATE '2026-03-03', DATE '2026-05-01') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2026005', '설계자', DATE '2026-03-23', DATE '2026-05-01') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2026005', '프로그래머', DATE '2026-03-30', DATE '2026-08-31') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2026005', '프로그래머', DATE '2026-03-30', DATE '2026-08-31') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2026005', '프로그래머', DATE '2026-04-06', DATE '2026-08-21') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2026005', '프로그래머', DATE '2026-04-06', DATE '2026-08-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026005', '프로그래머', DATE '2026-04-20', DATE '2026-06-19') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2026005', '프로그래머', DATE '2026-05-04', DATE '2026-08-31') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250010', 'P2026005', '테스터', DATE '2026-06-22', DATE '2026-08-31') /* 임하은 */;
-- P2026006 병원 통합예약 플랫폼 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170003', 'P2026006', 'PM', DATE '2026-02-02', DATE '2026-06-30') /* 김현주 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220005', 'P2026006', '설계자', DATE '2026-02-02', DATE '2026-03-13') /* 남윤아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200012', 'P2026006', '프로그래머', DATE '2026-03-03', DATE '2026-06-30') /* 권태윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2026006', '프로그래머', DATE '2026-03-09', DATE '2026-06-30') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220005', 'P2026006', '프로그래머', DATE '2026-03-16', DATE '2026-06-30') /* 남윤아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160003', 'P2026006', 'PL', DATE '2026-03-30', DATE '2026-06-30') /* 신혜원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180006', 'P2026006', '테스터', DATE '2026-05-18', DATE '2026-06-30') /* 안수진 */;
-- P2026007 WMS 모바일 확장
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2026007', 'PM', DATE '2026-04-01', DATE '2026-10-30') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2026007', 'PL', DATE '2026-05-04', DATE '2026-10-30') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2026007', '설계자', DATE '2026-05-04', DATE '2026-06-26') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240010', 'P2026007', '프로그래머', DATE '2026-05-04', DATE '2026-10-30') /* 한도현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2026007', '프로그래머', DATE '2026-05-18', DATE '2026-10-30') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026007', '프로그래머', DATE '2026-05-26', DATE '2026-10-16') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2026007', '프로그래머', DATE '2026-06-29', DATE '2026-10-30') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230010', 'P2026007', '테스터', DATE '2026-08-31', DATE '2026-10-30') /* 박서연 */;
-- P2026008 시설물 통합관리시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140005', 'P2026008', 'PM', DATE '2026-06-01', DATE '2027-02-26') /* 최영미 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2026008', '분석가', DATE '2026-06-01', DATE '2026-08-07') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160003', 'P2026008', '설계자', DATE '2026-07-06', DATE '2026-09-04') /* 신혜원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180005', 'P2026008', '설계자', DATE '2026-07-06', DATE '2026-09-23') /* 이재욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2026008', 'PL', DATE '2026-07-13', DATE '2027-02-26') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2026008', '설계자', DATE '2026-08-10', DATE '2026-09-23') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250012', 'P2026008', '프로그래머', DATE '2026-08-10', DATE '2027-02-26') /* 장준서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250015', 'P2026008', '프로그래머', DATE '2026-08-10', DATE '2027-02-26') /* 이예준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220005', 'P2026008', '프로그래머', DATE '2026-08-24', DATE '2027-02-26') /* 남윤아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220014', 'P2026008', '프로그래머', DATE '2026-08-24', DATE '2027-02-12') /* 전민영 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160003', 'P2026008', '프로그래머', DATE '2026-09-07', DATE '2027-02-12') /* 신혜원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220008', 'P2026008', '프로그래머', DATE '2026-09-28', DATE '2027-02-26') /* 윤성원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180006', 'P2026008', '테스터', DATE '2026-11-23', DATE '2027-02-26') /* 안수진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250002', 'P2026008', '테스터', DATE '2026-11-23', DATE '2027-02-26') /* 송하린 */;
-- P2026009 오픈마켓 입점 연동 플랫폼 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20130003', 'P2026009', 'PM', DATE '2026-05-04', DATE '2026-08-14') /* 이정훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2026009', '분석가', DATE '2026-05-04', DATE '2026-06-19') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2026009', '분석가', DATE '2026-05-04', DATE '2026-07-03') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2026009', '분석가', DATE '2026-05-04', DATE '2026-05-29') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2026009', 'PL', DATE '2026-06-01', DATE '2026-08-14') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2026009', '프로그래머', DATE '2026-06-01', DATE '2026-08-14') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180002', 'P2026009', '설계자', DATE '2026-06-08', DATE '2026-08-14') /* 임동현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2026009', '프로그래머', DATE '2026-07-06', DATE '2026-08-14') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240012', 'P2026009', '프로그래머', DATE '2026-07-06', DATE '2026-08-14') /* 오수아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250003', 'P2026009', '프로그래머', DATE '2026-07-20', DATE '2026-08-14') /* 윤채원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260006', 'P2026009', '프로그래머', DATE '2026-07-20', DATE '2026-08-14') /* 김서진 */;
-- P2026010 품질검사 데이터 분석 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026010', 'PM', DATE '2026-07-01', DATE '2026-11-20') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026010', '설계자', DATE '2026-07-01', DATE '2026-08-07') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2026010', 'PL', DATE '2026-07-20', DATE '2026-11-20') /* 권민정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260002', 'P2026010', '프로그래머', DATE '2026-07-27', DATE '2026-11-20') /* 권지호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2026010', '프로그래머', DATE '2026-08-03', DATE '2026-11-20') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026010', '프로그래머', DATE '2026-08-10', DATE '2026-11-20') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210015', 'P2026010', '테스터', DATE '2026-10-12', DATE '2026-11-20') /* 황수빈 */;
-- P2026011 품질관리(QMS) 시스템 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150002', 'P2026011', 'PM', DATE '2026-07-01', DATE '2027-01-29') /* 정재원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2026011', '설계자', DATE '2026-07-01', DATE '2026-08-28') /* 이지수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170009', 'P2026011', 'PL', DATE '2026-08-03', DATE '2027-01-29') /* 강은정 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190002', 'P2026011', '프로그래머', DATE '2026-08-03', DATE '2027-01-29') /* 강민호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210016', 'P2026011', '프로그래머', DATE '2026-08-18', DATE '2027-01-29') /* 백지민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250005', 'P2026011', '프로그래머', DATE '2026-08-24', DATE '2027-01-15') /* 조민재 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180007', 'P2026011', '프로그래머', DATE '2026-08-31', DATE '2027-01-29') /* 이지수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200011', 'P2026011', '테스터', DATE '2026-11-23', DATE '2027-01-29') /* 조예진 */;
-- P2026012 여신관리시스템 차세대 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150008', 'P2026012', 'PL', DATE '2026-08-03', DATE '2027-05-31') /* 조성민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170003', 'P2026012', 'PM', DATE '2026-08-03', DATE '2027-05-31') /* 김현주 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2026012', '분석가', DATE '2026-08-03', DATE '2026-10-16') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2026012', '분석가', DATE '2026-08-03', DATE '2026-10-16') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2026012', '설계자', DATE '2026-09-14', DATE '2026-11-20') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170005', 'P2026012', '설계자', DATE '2026-09-14', DATE '2026-12-11') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180002', 'P2026012', '프로그래머', DATE '2026-10-19', DATE '2027-05-31') /* 임동현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2026012', '설계자', DATE '2026-10-19', DATE '2026-12-11') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250007', 'P2026012', '프로그래머', DATE '2026-10-19', DATE '2027-05-31') /* 안태민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240012', 'P2026012', '프로그래머', DATE '2026-11-02', DATE '2027-05-31') /* 오수아 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260004', 'P2026012', '프로그래머', DATE '2026-11-02', DATE '2027-05-14') /* 황민서 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220012', 'P2026012', '프로그래머', DATE '2026-11-16', DATE '2027-05-31') /* 안현수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170002', 'P2026012', '프로그래머', DATE '2026-11-23', DATE '2027-05-14') /* 홍지은 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190009', 'P2026012', '프로그래머', DATE '2026-11-23', DATE '2027-04-30') /* 신재혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210002', 'P2026012', '프로그래머', DATE '2026-12-14', DATE '2027-05-31') /* 김지훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260009', 'P2026012', '프로그래머', DATE '2026-12-14', DATE '2027-03-31') /* 박지안 */;
-- P2026013 모바일 학생서비스 앱 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2026013', 'PL', DATE '2026-09-01', DATE '2027-02-26') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180001', 'P2026013', '분석가', DATE '2026-09-01', DATE '2026-10-02') /* 임재형 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190007', 'P2026013', 'PM', DATE '2026-09-01', DATE '2027-02-26') /* 서태준 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2026013', '분석가', DATE '2026-09-01', DATE '2026-10-08') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2026013', '설계자', DATE '2026-09-28', DATE '2026-11-20') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230009', 'P2026013', '프로그래머', DATE '2026-10-19', DATE '2027-02-26') /* 서준혁 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260006', 'P2026013', '프로그래머', DATE '2026-10-19', DATE '2027-02-26') /* 김서진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2026013', '프로그래머', DATE '2026-10-26', DATE '2027-02-12') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210015', 'P2026013', '테스터', DATE '2026-12-28', DATE '2027-02-26') /* 황수빈 */;
-- P2026014 물류센터 자동발주 시스템 구축
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20130003', 'P2026014', 'PM', DATE '2026-09-01', DATE '2027-03-31') /* 이정훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2026014', 'PL', DATE '2026-09-01', DATE '2027-03-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2026014', '분석가', DATE '2026-09-01', DATE '2026-10-08') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210010', 'P2026014', '분석가', DATE '2026-09-01', DATE '2026-10-23') /* 양성훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220002', 'P2026014', '설계자', DATE '2026-09-28', DATE '2026-12-11') /* 서민지 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200004', 'P2026014', '프로그래머', DATE '2026-10-26', DATE '2027-03-31') /* 박민수 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210008', 'P2026014', '프로그래머', DATE '2026-11-09', DATE '2027-03-31') /* 최우진 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230007', 'P2026014', '프로그래머', DATE '2026-11-09', DATE '2027-03-19') /* 문태현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240010', 'P2026014', '프로그래머', DATE '2026-11-09', DATE '2027-03-31') /* 한도현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026014', '설계자', DATE '2026-11-23', DATE '2026-12-11') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2026014', '프로그래머', DATE '2026-12-14', DATE '2027-01-22') /* 송기훈 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20220001', 'P2026014', '테스터', DATE '2027-01-18', DATE '2027-03-31') /* 고은지 */;
-- P2026015 설비자산관리(EAM) 운영·유지보수
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150002', 'P2026015', 'PM', DATE '2026-07-01', DATE '2027-06-30') /* 정재원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200012', 'P2026015', '프로그래머', DATE '2026-07-01', DATE '2027-06-30') /* 권태윤 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210014', 'P2026015', '프로그래머', DATE '2026-08-03', DATE '2027-06-30') /* 오승민 */;
-- P2026016 개인정보 보호 강화 진단·개선
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160005', 'P2026016', 'PM', DATE '2026-10-12', DATE '2027-01-29') /* 윤상철 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20150005', 'P2026016', '프로그래머', DATE '2026-11-23', DATE '2027-01-29') /* 박소연 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200009', 'P2026016', '프로그래머', DATE '2026-11-23', DATE '2027-01-29') /* 송지혜 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20250010', 'P2026016', '테스터', DATE '2026-12-28', DATE '2027-01-29') /* 임하은 */;
-- P2026017 AI 학습 분석 정보화전략계획(ISP)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140007', 'P2026017', 'PM', DATE '2026-11-02', DATE '2027-01-29') /* 한동욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200005', 'P2026017', '분석가', DATE '2026-11-02', DATE '2027-01-29') /* 장혜린 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160007', 'P2026017', '설계자', DATE '2026-11-23', DATE '2027-01-29') /* 권민정 */;
-- P2026018 오픈뱅킹 연계 고도화
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20140007', 'P2026018', 'PM', DATE '2026-09-14', DATE '2027-02-26') /* 한동욱 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2026018', '설계자', DATE '2026-11-09', DATE '2026-12-11') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20180011', 'P2026018', 'PL', DATE '2026-11-09', DATE '2027-02-26') /* 전상민 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20160006', 'P2026018', '프로그래머', DATE '2026-11-23', DATE '2027-02-26') /* 이승현 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20210004', 'P2026018', '프로그래머', DATE '2026-11-23', DATE '2027-02-12') /* 한지원 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20260002', 'P2026018', '프로그래머', DATE '2026-11-23', DATE '2027-02-26') /* 권지호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20170010', 'P2026018', '프로그래머', DATE '2026-12-14', DATE '2027-02-26') /* 오진우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230001', 'P2026018', '테스터', DATE '2027-01-11', DATE '2027-02-26') /* 신유진 */;
-- P2027001 한빛캐피탈 정보시스템 운영·유지보수(2027)
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190015', 'P2027001', '프로그래머', DATE '2027-01-04', DATE '2027-12-31') /* 류승우 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20200006', 'P2027001', 'PM', DATE '2027-01-04', DATE '2027-12-31') /* 황준기 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20230003', 'P2027001', '프로그래머', DATE '2027-01-04', DATE '2027-12-31') /* 유진호 */;
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20240003', 'P2027001', '프로그래머', DATE '2027-01-04', DATE '2027-12-31') /* 이도윤 */;
-- P2027002 오픈마켓 입점 연동 플랫폼 재착수
INSERT INTO Assignment (EmployeeID, ProjectID, Role, AssignStartDate, AssignEndDate) VALUES ('20190013', 'P2027002', 'PM', DATE '2027-02-01', DATE '2027-07-30') /* 송기훈 */;

-- ============================================================
-- 10. Evaluation — 종료된 프로젝트의 고객·PM·동료 평가
-- 평점: 1 매우 미흡 · 2 미흡 · 3 보통 · 4 우수 · 5 매우 우수 (DAR-015)
-- 평가일은 실제 종료일 이후 (DAR-014). 고객평가는 PM이 대리 입력 (AS-13)
-- 평가 대기: P2026010(11/20 종료, 평가 전) / P2026007(PM평가만 완료, 고객·동료 평가 전)
-- 중단 프로젝트 P2025013은 PM평가만, P2026009는 평가 없음
-- ============================================================

-- P2024014 가람시 스마트 민원포털 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20220012', '20170003', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20230007', '20170003', NULL, NULL, 4, '민원 처리 현황 통계 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20240001', '20170003', NULL, NULL, 3, '본인인증 연계 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20170003', '20230001', NULL, NULL, 4, '업무 분장이 명확하고 필요한 결정을 빠르게 내려 줌', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20220012', '20200006', NULL, NULL, 4, '본인인증 연계 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '민원 처리 현황 통계 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20220012', '20230001', NULL, NULL, 4, '민원 처리 현황 통계 운영 이관 문서를 꼼꼼히 작성함', 4, NULL, DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230003', '20200006', NULL, NULL, 5, NULL, 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230010', '20200006', NULL, NULL, 5, '본인인증 연계 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20200006', '20170003', NULL, NULL, 5, '코드 리뷰를 꾸준히 운영해 통합테스트 결함이 크게 줄었음', 4, '본인인증 연계 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-04-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20200006', '20170004', NULL, NULL, 5, '기술 이슈를 앞서 해결해 팀원들이 막힘 없이 민원 처리 현황 통계 개발을 진행함', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2025-04-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20230001', '20170003', NULL, NULL, 4, '민원 신청 화면 회귀 테스트를 반복 수행해 오픈 품질을 높임', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20170004', '20210002', NULL, NULL, 4, '본인인증 연계 개발을 일정 안에 안정적으로 마침', 4, NULL, DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20200004', '20230003', NULL, NULL, 4, NULL, 5, '본인인증 연계 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20210002', '20230003', NULL, NULL, 4, '민원 신청 화면 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, NULL, DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230001', '20210002', NULL, NULL, 4, '민원 신청 화면 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230003', '20210002', NULL, NULL, 5, NULL, 4, NULL, DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20240001', '20230003', NULL, NULL, 4, '처음 맡은 민원 처리 현황 통계 업무도 빠르게 익혀 일정 안에 마침', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-04-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20200004', '20170003', NULL, NULL, 3, '민원 처리 현황 통계 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20210002', '20170003', NULL, NULL, 4, '처음 맡은 민원 처리 현황 통계 업무도 빠르게 익혀 일정 안에 마침', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20210014', '20170003', NULL, NULL, 3, '요구사항 정리는 마쳤으나 일부 항목이 모호해 설계 단계에서 다시 확인함', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20230010', '20170003', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 4, '다른 파트와의 협의가 원활했음', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230001', '20200004', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230007', '20200004', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 민원 처리 현황 통계 개발을 마무리함', 4, NULL, DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024014', '고객', '20200006', NULL, cc.ContactID, '20170003', 4, '전자 결재 연계 화면이 현업 업무 흐름에 맞게 구성됨', 4, NULL, DATE '2025-04-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20170004', '20240001', NULL, NULL, 4, '민원 신청 화면 운영 이관 문서를 꼼꼼히 작성함', 5, NULL, DATE '2025-04-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20200004', '20230010', NULL, NULL, 4, '처음 맡은 민원 신청 화면 업무도 빠르게 익혀 일정 안에 마침', 4, NULL, DATE '2025-04-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20230007', '20230010', NULL, NULL, 4, '민원 처리 현황 통계 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-04-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20170004', '20170003', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2025-04-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', 'PM', '20230003', '20170003', NULL, NULL, 5, '데이터 모델을 업무 규칙에 맞게 정규화해 이후 기능 추가가 쉬웠음', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-04-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20170004', '20220012', NULL, NULL, 4, '맡은 전자 결재 연계 기능을 요구사항대로 구현했고 결함 수정도 빠름', 3, NULL, DATE '2025-04-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024014', '동료', '20240001', '20220012', NULL, NULL, 4, '민원 신청 화면 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, NULL, DATE '2025-04-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024014', '고객', '20170003', NULL, cc.ContactID, '20170003', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-04-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024014', '고객', '20220012', NULL, cc.ContactID, '20170003', 4, '민원 신청 화면 관련 문의에 정확하게 답변해 줌', 4, '문의에 빠르게 회신해 줌', DATE '2025-04-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024014', '고객', '20210002', NULL, cc.ContactID, '20170003', 5, '현업 요구를 정확히 이해하고 민원 신청 화면에 반영해 현업 만족도가 높았음', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-04-21' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
-- P2024016 창고관리시스템(WMS) 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20190007', '20230009', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 재고 실사 기능 개발을 마무리함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-03-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20160006', '20120001', NULL, NULL, 4, '개발 범위와 일정을 현실적으로 조정해 무리 없이 마무리함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-03-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20120001', '20200002', NULL, NULL, 5, '무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌', 5, '재고 실사 기능 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2025-03-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20190007', '20200002', NULL, NULL, 4, '재고 실사 기능 운영 이관 문서를 꼼꼼히 작성함', 5, NULL, DATE '2025-03-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20190012', '20200002', NULL, NULL, 5, '입출고 처리 화면 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2025-03-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20190012', '20120001', NULL, NULL, 4, '재고 실사 기능 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-03-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20190007', '20120001', NULL, NULL, 3, '바코드 스캐너 연동 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 5, '입출고 처리 화면 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2025-03-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20210008', '20120001', NULL, NULL, 4, '맡은 입출고 처리 화면 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2025-03-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20230009', '20120001', NULL, NULL, 5, '재고 실사 기능 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-03-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', 'PM', '20200002', '20120001', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2025-03-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024016', '고객', '20120001', NULL, cc.ContactID, '20120001', 3, '바코드 스캐너 연동 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 5, '현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄', DATE '2025-03-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '윤아름';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024016', '고객', '20160006', NULL, cc.ContactID, '20120001', 4, '재고 실사 기능 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 5, '회의마다 결정 사항을 정리해 공유해 줘 신뢰가 감', DATE '2025-03-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '윤아름';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20190007', '20190012', NULL, NULL, 4, '재고 실사 기능 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2025-03-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024016', '동료', '20210008', '20190012', NULL, NULL, 5, '까다로운 입출고 처리 화면 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, NULL, DATE '2025-03-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024016', '고객', '20190007', NULL, cc.ContactID, '20120001', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-03-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '윤아름';
-- P2024018 도담대학교 차세대 학사정보시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20190009', '20210014', NULL, NULL, 4, '수강신청 개발을 일정 안에 안정적으로 마침', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-09-03');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20170005', '20240003', NULL, NULL, 4, '처음 맡은 졸업 사정 업무도 빠르게 익혀 일정 안에 마침', 4, NULL, DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20180011', '20210015', NULL, NULL, 4, '성적 관리 기술 검토를 먼저 해 개발 방향을 빨리 정함', 4, NULL, DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20200011', '20210015', NULL, NULL, 3, '성적 관리 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20210010', '20240003', NULL, NULL, 5, '데이터 모델을 업무 규칙에 맞게 정규화해 이후 기능 추가가 쉬웠음', 5, NULL, DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20210015', '20130003', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-09-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20190010', '20130003', NULL, NULL, 4, '등록금 고지·수납 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-09-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20180001', '20130003', NULL, NULL, 4, '학적 변동 처리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '다른 파트와의 협의가 원활했음', DATE '2025-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20180011', '20130003', NULL, NULL, 4, '신규 인원의 개발 환경 구성과 온보딩을 잘 지원함', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024018', '고객', '20180011', NULL, cc.ContactID, '20130003', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-09-09' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '도담대학교' AND cc.ContactName = '유혜원';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20150008', '20130003', NULL, NULL, 5, '현업 인터뷰를 체계적으로 진행해 요구사항 누락이 거의 없었음', 4, '졸업 사정 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20170005', '20130003', NULL, NULL, 4, '학적 변동 처리 개발을 일정 안에 안정적으로 마침', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20190009', '20130003', NULL, NULL, 4, '맡은 수강신청 기능을 요구사항대로 구현했고 결함 수정도 빠름', 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20240003', '20130003', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20180007', '20130003', NULL, NULL, 4, '수강신청 운영 이관 문서를 꼼꼼히 작성함', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20200011', '20130003', NULL, NULL, 3, '테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20210014', '20130003', NULL, NULL, 5, '성적 관리 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20220002', '20130003', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 수강신청 개발을 마무리함', 4, '수강신청 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20150008', '20180011', NULL, NULL, 3, NULL, 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20190009', '20190010', NULL, NULL, 4, '처음 맡은 등록금 고지·수납 업무도 빠르게 익혀 일정 안에 마침', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20200011', '20180011', NULL, NULL, 3, '결함 등록은 충실하나 우선순위 구분이 부족했음', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20220002', '20180011', NULL, NULL, 5, '수강신청 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, NULL, DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', 'PM', '20210010', '20130003', NULL, NULL, 5, '졸업 사정 테이블과 화면 설계를 꼼꼼히 해 개발 중 설계 변경이 거의 없었음', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-09-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024018', '고객', '20130003', NULL, cc.ContactID, '20130003', 4, '등록금 고지·수납 화면이 현업 업무 흐름에 맞게 구성됨', 4, NULL, DATE '2025-09-15' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '도담대학교' AND cc.ContactName = '유혜원';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20180001', '20180007', NULL, NULL, 3, NULL, 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2025-09-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20190009', '20180007', NULL, NULL, 4, '성적 관리 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-09-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024018', '동료', '20210015', '20180007', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 3, NULL, DATE '2025-09-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024018', '고객', '20170005', NULL, cc.ContactID, '20130003', 3, '요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음', 4, NULL, DATE '2025-09-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '도담대학교' AND cc.ContactName = '유혜원';
-- P2024019 품질관리(QMS) 시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20150002', '20190015', NULL, NULL, 4, '주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌', 4, '다른 파트와의 협의가 원활했음', DATE '2025-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20160001', '20190015', NULL, NULL, 4, '변경 관리 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2025-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20230013', '20190015', NULL, NULL, 4, '맡은 시험 성적서 관리 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, NULL, DATE '2025-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20150002', '20190013', NULL, NULL, 4, NULL, 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20190002', '20190013', NULL, NULL, 3, '시험 성적서 관리 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2025-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20250002', '20150002', NULL, NULL, 4, '시험 성적서 관리 회귀 테스트를 반복 수행해 오픈 품질을 높임', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2025-06-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20190013', '20150002', NULL, NULL, 3, '요구사항 정리는 마쳤으나 일부 항목이 모호해 설계 단계에서 다시 확인함', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-06-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20190015', '20150002', NULL, NULL, 4, '변경 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-06-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024019', '고객', '20150002', NULL, cc.ContactID, '20150002', 4, '일탈 관리 관련 문의에 정확하게 답변해 줌', 4, '문의에 빠르게 회신해 줌', DATE '2025-06-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20160001', '20150002', NULL, NULL, 3, '설계 일정은 맞췄으나 일부 화면 설계가 늦게 확정됨', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-06-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20230013', '20150002', NULL, NULL, 3, '시험 성적서 관리 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-06-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20190015', '20230013', NULL, NULL, 5, NULL, 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2025-06-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20250002', '20230013', NULL, NULL, 4, NULL, 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2025-06-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20160007', '20150002', NULL, NULL, 3, '개발 관리는 무난하나 변경 요청 반영이 늦어진 때가 있음', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2025-06-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', 'PM', '20190002', '20150002', NULL, NULL, 3, '변경 관리 기능 일부가 요구사항과 달라 수정이 필요했음', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2025-06-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024019', '고객', '20190002', NULL, cc.ContactID, '20150002', 4, '시험 성적서 관리 오류를 신속하게 원인 분석해 조치함', 3, NULL, DATE '2025-06-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20160001', '20160007', NULL, NULL, 3, '설계 일정은 맞췄으나 일부 화면 설계가 늦게 확정됨', 4, NULL, DATE '2025-06-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20190013', '20160007', NULL, NULL, 4, '요구사항 정의서를 기한 안에 작성하고 변경 이력도 잘 관리함', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-06-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20190015', '20160007', NULL, NULL, 5, '일탈 관리 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 4, NULL, DATE '2025-06-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024019', '동료', '20190015', '20250002', NULL, NULL, 4, '시험 성적서 관리 운영 이관 문서를 꼼꼼히 작성함', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-06-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024019', '고객', '20160007', NULL, cc.ContactID, '20150002', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-06-20' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
-- P2024021 정산 배치 성능 개선
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', '동료', '20150005', '20200009', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2025-03-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', '동료', '20220001', '20200009', NULL, NULL, 4, NULL, 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2025-03-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', '동료', '20240010', '20200009', NULL, NULL, 5, NULL, 4, NULL, DATE '2025-03-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', 'PM', '20200009', '20150005', NULL, NULL, 4, '정산 대사 리포트 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2025-03-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024021', '고객', '20150005', NULL, cc.ContactID, '20150005', 4, '정산 대사 리포트 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-03-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '이수현';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', 'PM', '20240010', '20150005', NULL, NULL, 4, '정산 집계 쿼리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '정산 집계 쿼리 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-03-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', 'PM', '20220001', '20150005', NULL, NULL, 3, '판매자 정산 배치 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-03-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', '동료', '20240010', '20210004', NULL, NULL, 5, NULL, 5, '정산 대사 리포트 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2025-03-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', 'PM', '20210004', '20150005', NULL, NULL, 4, '정산 대사 리포트 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-03-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2024021', '고객', '20210004', NULL, cc.ContactID, '20150005', 4, '정산 집계 쿼리 오류를 신속하게 원인 분석해 조치함', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2025-03-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '이수현';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2024021', '동료', '20210004', '20240010', NULL, NULL, 5, '정산 집계 쿼리 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2025-03-19');
-- P2025001 한빛캐피탈 정보시스템 운영·유지보수(2025)
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20180002', '20230003', NULL, NULL, 5, NULL, 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2026-01-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20200006', '20230003', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 4, NULL, DATE '2026-01-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20240014', '20230003', NULL, NULL, 4, NULL, 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2026-01-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', 'PM', '20230003', '20200006', NULL, NULL, 4, '고객 상담 화면 개발을 일정 안에 안정적으로 마침', 4, '여신 원장 배치 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', 'PM', '20240014', '20200006', NULL, NULL, 5, '여신 원장 배치 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20180002', '20240014', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 고객 상담 화면 개발을 마무리함', 5, '여신 원장 배치 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20200006', '20240014', NULL, NULL, 4, '주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌', 5, '여신 원장 배치 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025001', '고객', '20180002', NULL, cc.ContactID, '20200006', 3, '요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음', 4, '문의에 빠르게 회신해 줌', DATE '2026-01-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '박정우';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025001', '고객', '20200006', NULL, cc.ContactID, '20200006', 5, '현업 요구를 정확히 이해하고 여신 원장 배치에 반영해 현업 만족도가 높았음', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2026-01-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '박정우';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', '동료', '20200006', '20180002', NULL, NULL, 4, '여신 원장 배치 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌', 4, NULL, DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025001', 'PM', '20180002', '20200006', NULL, NULL, 3, '고객 상담 화면 기능 일부가 요구사항과 달라 수정이 필요했음', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-01-14');
-- P2025002 세운저축은행 정보시스템 운영·유지보수(2025)
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025002', 'PM', '20160003', '20190013', NULL, NULL, 5, '까다로운 규제 보고 자료 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025002', '고객', '20190013', NULL, cc.ContactID, '20190013', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2026-01-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '이수경';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025002', 'PM', '20150008', '20190013', NULL, NULL, 4, '대외기관 연계 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-01-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025002', '동료', '20150008', '20160003', NULL, NULL, 4, '대외기관 연계 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-01-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025002', '동료', '20190013', '20150008', NULL, NULL, 4, '이슈가 생기면 먼저 나서서 고객과 협의함', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-01-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025002', '고객', '20150008', NULL, cc.ContactID, '20190013', 4, '규제 보고 자료 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2026-01-22' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '이수경';
-- P2025003 설비 데이터 수집 체계 정보화전략계획(ISP)
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025003', '고객', '20170010', NULL, cc.ContactID, '20170010', 4, '관련 문의에 정확하게 답변해 줌', 4, NULL, DATE '2025-04-09' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한울에너지' AND cc.ContactName = '송태경';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025003', '동료', '20170010', '20220014', NULL, NULL, 4, '업무 분장이 명확하고 필요한 결정을 빠르게 내려 줌', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025003', '동료', '20180005', '20220014', NULL, NULL, 5, NULL, 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025003', 'PM', '20220014', '20170010', NULL, NULL, 3, '요구사항 정리는 마쳤으나 일부 항목이 모호해 설계 단계에서 다시 확인함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-04-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025003', 'PM', '20180005', '20170010', NULL, NULL, 3, '설계 일정은 맞췄으나 일부 화면 설계가 늦게 확정됨', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-04-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025003', '고객', '20180005', NULL, cc.ContactID, '20170010', 4, '화면이 현업 업무 흐름에 맞게 구성됨', 4, NULL, DATE '2025-04-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한울에너지' AND cc.ContactName = '송태경';
-- P2025004 구매 발주 시스템 개선
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025004', 'PM', '20220008', '20160005', NULL, NULL, 4, '발주서 출력 개발을 일정 안에 안정적으로 마침', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-03-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025004', 'PM', '20250003', '20160005', NULL, NULL, 4, '입고 예정 조회 운영 이관 문서를 꼼꼼히 작성함', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-03-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025004', '고객', '20220008', NULL, cc.ContactID, '20160005', 5, '구매 요청 결재 요구사항을 업무 담당자보다 더 꼼꼼히 챙겨 줌', 4, NULL, DATE '2025-03-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025004', '고객', '20160005', NULL, cc.ContactID, '20160005', 5, '기존 업무 방식의 문제점까지 짚어 입고 예정 조회 개선안을 제안함', 4, NULL, DATE '2025-03-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025004', '동료', '20160005', '20250003', NULL, NULL, 4, '발주서 출력 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-03-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025004', '동료', '20220008', '20250003', NULL, NULL, 4, '구매 요청 결재 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, NULL, DATE '2025-03-19');
-- P2025005 판매자센터 상품 등록 개선
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', '동료', '20170010', '20240012', NULL, NULL, 4, '주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2025-04-02');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', 'PM', '20190012', '20170010', NULL, NULL, 4, '등록 오류 안내 회귀 테스트를 반복 수행해 오픈 품질을 높임', 4, '등록 오류 안내 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', '동료', '20170010', '20200005', NULL, NULL, 3, NULL, 5, NULL, DATE '2025-04-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', 'PM', '20240012', '20170010', NULL, NULL, 3, '상품 일괄 등록 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2025-04-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', 'PM', '20200005', '20170010', NULL, NULL, 4, '등록 오류 안내 운영 이관 문서를 꼼꼼히 작성함', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-04-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025005', '고객', '20170010', NULL, cc.ContactID, '20170010', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 5, '회의마다 결정 사항을 정리해 공유해 줘 신뢰가 감', DATE '2025-04-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '한소희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', '동료', '20170010', '20190012', NULL, NULL, 4, NULL, 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2025-04-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', '동료', '20200005', '20190012', NULL, NULL, 5, '상품 일괄 등록 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, '옵션 관리 화면 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2025-04-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025005', '동료', '20240012', '20190012', NULL, NULL, 4, NULL, 5, NULL, DATE '2025-04-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025005', '고객', '20200005', NULL, cc.ContactID, '20170010', 5, '기존 업무 방식의 문제점까지 짚어 상품 일괄 등록 개선안을 제안함', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-04-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '한소희';
-- P2025006 POS 연동 재고관리 시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20160001', '20170009', NULL, NULL, 4, '설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-08-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20220001', '20170009', NULL, NULL, 5, NULL, 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2025-08-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20220014', '20170009', NULL, NULL, 4, '점포별 재고 조회 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, NULL, DATE '2025-08-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20210016', '20140005', NULL, NULL, 4, '요구사항 정의서를 기한 안에 작성하고 변경 이력도 잘 관리함', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2025-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20250005', '20140005', NULL, NULL, 5, '자동 보충 발주 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20250005', '20160001', NULL, NULL, 4, '점포별 재고 조회 개발을 일정 안에 안정적으로 마침', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20170009', '20140005', NULL, NULL, 3, '개발 관리는 무난하나 변경 요청 반영이 늦어진 때가 있음', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20220014', '20140005', NULL, NULL, 4, '점포별 재고 조회 운영 이관 문서를 꼼꼼히 작성함', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2025-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20140005', '20170002', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 2, NULL, DATE '2025-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20170009', '20170002', NULL, NULL, 3, '팀원별 업무량 편차를 더 일찍 조정했으면 좋았음', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20160001', '20140005', NULL, NULL, 4, '자동 보충 발주 테이블 설계 변경 이력을 잘 관리함', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2025-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20140005', '20220014', NULL, NULL, 3, NULL, 4, NULL, DATE '2025-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20170002', '20140005', NULL, NULL, 3, '점포별 재고 조회 기능 일부가 요구사항과 달라 수정이 필요했음', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20250003', '20140005', NULL, NULL, 4, '맡은 점포별 재고 조회 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20140005', '20250005', NULL, NULL, 5, '무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌', 4, NULL, DATE '2025-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20170009', '20250005', NULL, NULL, 3, NULL, 4, NULL, DATE '2025-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025006', '고객', '20170009', NULL, cc.ContactID, '20140005', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2025-08-13' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', 'PM', '20220001', '20140005', NULL, NULL, 4, '점포별 재고 조회 회귀 테스트를 반복 수행해 오픈 품질을 높임', 4, '다른 파트와의 협의가 원활했음', DATE '2025-08-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20160001', '20210016', NULL, NULL, 5, NULL, 5, NULL, DATE '2025-08-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025006', '동료', '20170009', '20210016', NULL, NULL, 3, NULL, 4, NULL, DATE '2025-08-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025006', '고객', '20140005', NULL, cc.ContactID, '20140005', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2025-08-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025006', '고객', '20170002', NULL, cc.ContactID, '20140005', 5, '기존 업무 방식의 문제점까지 짚어 점포별 재고 조회 개선안을 제안함', 5, '어려운 요청도 가능한 대안을 먼저 제시해 줘 협의가 수월했음', DATE '2025-08-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
-- P2025007 보상업무 시스템 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20200005', '20140007', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 보상 접수 화면 개발을 마무리함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20140007', '20230009', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20230001', '20140007', NULL, NULL, 3, '결함 등록은 충실하나 우선순위 구분이 부족했음', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2025-09-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20140007', '20240012', NULL, NULL, 5, NULL, 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2025-09-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20230001', '20240012', NULL, NULL, 3, NULL, 4, NULL, DATE '2025-09-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20230009', '20240012', NULL, NULL, 5, '까다로운 지급 심사 배치 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, NULL, DATE '2025-09-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20210010', '20140007', NULL, NULL, 5, '기술 이슈를 앞서 해결해 팀원들이 막힘 없이 손해사정 연계 API 개발을 진행함', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2025-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20160006', '20140007', NULL, NULL, 4, '맡은 손해사정 연계 API 기능을 요구사항대로 구현했고 결함 수정도 빠름', 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20240012', '20140007', NULL, NULL, 4, '처음 맡은 보상 접수 화면 업무도 빠르게 익혀 일정 안에 마침', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025007', '고객', '20160006', NULL, cc.ContactID, '20140007', 4, '보상 접수 화면 화면이 현업 업무 흐름에 맞게 구성됨', 5, NULL, DATE '2025-09-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '오세훈';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025007', '고객', '20140007', NULL, cc.ContactID, '20140007', 4, '보상 접수 화면 오류를 신속하게 원인 분석해 조치함', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2025-09-11' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '오세훈';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20230009', '20230001', NULL, NULL, 4, '손해사정 연계 API 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 3, NULL, DATE '2025-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', 'PM', '20230009', '20140007', NULL, NULL, 4, '손해사정 연계 API 개발을 일정 안에 안정적으로 마침', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-09-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20200005', '20210010', NULL, NULL, 4, '손해사정 연계 API 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-09-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20230001', '20210010', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2025-09-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025007', '동료', '20140007', '20200005', NULL, NULL, 4, NULL, 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2025-09-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025007', '고객', '20210010', NULL, cc.ContactID, '20140007', 4, '보상 접수 화면 관련 문의에 정확하게 답변해 줌', 5, '어려운 요청도 가능한 대안을 먼저 제시해 줘 협의가 수월했음', DATE '2025-09-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '오세훈';
-- P2025008 생산관리(MES) 구축 1단계
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20210002', '20160005', NULL, NULL, 5, '생산 실적 집계 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20200009', '20160005', NULL, NULL, 4, '현업 담당자와 회의 내용을 바로 정리해 확인받음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20230007', '20160005', NULL, NULL, 4, '작업 지시 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20240010', '20160005', NULL, NULL, 4, '설비 가동 모니터링 운영 이관 문서를 꼼꼼히 작성함', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20210008', '20160005', NULL, NULL, 3, '설비 가동 모니터링 기능 일부가 요구사항과 달라 수정이 필요했음', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20210016', '20160005', NULL, NULL, 4, '작업 지시 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, '작업 지시 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20170004', '20160005', NULL, NULL, 3, '설비 가동 모니터링 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20190007', '20160005', NULL, NULL, 4, 'LOT 추적 기술 검토를 먼저 해 개발 방향을 빨리 정함', 4, '설비 가동 모니터링 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025008', '고객', '20190007', NULL, cc.ContactID, '20160005', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-10-20' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20160005', '20200009', NULL, NULL, 4, '고객 요청의 우선순위를 정리해 줘 무엇부터 할지 분명했음', 4, NULL, DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20190007', '20210002', NULL, NULL, 5, NULL, 4, NULL, DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20190012', '20210002', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20230007', '20200009', NULL, NULL, 3, '설계 일정은 맞췄으나 일부 화면 설계가 늦게 확정됨', 4, NULL, DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', 'PM', '20190012', '20160005', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-10-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025008', '고객', '20210008', NULL, cc.ContactID, '20160005', 3, 'LOT 추적 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, NULL, DATE '2025-10-21' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20210002', '20210016', NULL, NULL, 5, NULL, 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-10-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20210008', '20170004', NULL, NULL, 4, NULL, 4, '생산 실적 집계 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2025-10-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20230007', '20170004', NULL, NULL, 5, '데이터 모델을 업무 규칙에 맞게 정규화해 이후 기능 추가가 쉬웠음', 5, 'LOT 추적 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2025-10-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20170004', '20190007', NULL, NULL, 4, '처음 맡은 LOT 추적 업무도 빠르게 익혀 일정 안에 마침', 2, NULL, DATE '2025-10-22');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20190012', '20190007', NULL, NULL, 4, NULL, 5, NULL, DATE '2025-10-22');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025008', '고객', '20210016', NULL, cc.ContactID, '20160005', 4, '설비 가동 모니터링 관련 문의에 정확하게 답변해 줌', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-10-23' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20160005', '20190012', NULL, NULL, 4, '업무 분장이 명확하고 필요한 결정을 빠르게 내려 줌', 4, NULL, DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20160005', '20230007', NULL, NULL, 4, '이슈가 생기면 먼저 나서서 고객과 협의함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20190007', '20230007', NULL, NULL, 4, NULL, 5, NULL, DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025008', '동료', '20210002', '20230007', NULL, NULL, 4, '맡은 작업 지시 기능을 요구사항대로 구현했고 결함 수정도 빠름', 3, NULL, DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025008', '고객', '20160005', NULL, cc.ContactID, '20160005', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 5, '현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄', DATE '2025-10-27' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
-- P2025009 채권 추심 관리 기능 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20190013', '20200002', NULL, NULL, 4, '주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2025-05-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20210002', '20200002', NULL, NULL, 3, '추심 실적 리포트 기능 일부가 요구사항과 달라 수정이 필요했음', 5, NULL, DATE '2025-05-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20190013', '20180006', NULL, NULL, 4, NULL, 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-05-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20200002', '20180006', NULL, NULL, 4, '추심 실적 리포트 개발을 일정 안에 안정적으로 마침', 5, NULL, DATE '2025-05-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20210002', '20180006', NULL, NULL, 5, NULL, 4, NULL, DATE '2025-05-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', '동료', '20190013', '20210002', NULL, NULL, 4, NULL, 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2025-05-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', 'PM', '20200002', '20190013', NULL, NULL, 3, '추심 대상 조회 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025009', '고객', '20210002', NULL, cc.ContactID, '20190013', 5, '상담 이력 관리 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-05-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', 'PM', '20180006', '20190013', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025009', 'PM', '20210002', '20190013', NULL, NULL, 4, '상담 이력 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-05-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025009', '고객', '20200002', NULL, cc.ContactID, '20190013', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2025-05-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025009', '고객', '20190013', NULL, cc.ContactID, '20190013', 4, '상담 이력 관리 오류를 신속하게 원인 분석해 조치함', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-05-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
-- P2025010 운송장 출력 모듈 개선
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025010', '동료', '20120001', '20220008', NULL, NULL, 4, '업무 분장이 명확하고 필요한 결정을 빠르게 내려 줌', 4, NULL, DATE '2025-05-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025010', '동료', '20250007', '20220008', NULL, NULL, 5, '택배사 연동 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, NULL, DATE '2025-05-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025010', '고객', '20250007', NULL, cc.ContactID, '20120001', 5, '오픈 이후 안정화 대응이 빨라 업무 공백이 없었음', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-05-13' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025010', '동료', '20120001', '20250007', NULL, NULL, 4, NULL, 5, NULL, DATE '2025-05-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025010', 'PM', '20220008', '20120001', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 택배사 연동 개발을 마무리함', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025010', '고객', '20120001', NULL, cc.ContactID, '20120001', 5, '출력 이력 관리 요구사항을 업무 담당자보다 더 꼼꼼히 챙겨 줌', 5, NULL, DATE '2025-05-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025010', '고객', '20220008', NULL, cc.ContactID, '20120001', 5, '출력 이력 관리 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-05-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025010', 'PM', '20250007', '20120001', NULL, NULL, 4, '맡은 출력 이력 관리 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-05-16');
-- P2025011 모바일 진료예약 앱 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20200004', '20170010', NULL, NULL, 4, '병원 예약 API 업무 규칙을 사례 중심으로 정리해 설계자가 이해하기 쉬웠음', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2025-10-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20220008', '20170010', NULL, NULL, 4, '진료 예약 화면 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2025-10-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20170010', '20220008', NULL, NULL, 5, '무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌', 4, NULL, DATE '2025-10-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20250010', '20220008', NULL, NULL, 4, '진료 예약 화면 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2025-10-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20220012', '20170010', NULL, NULL, 4, '맡은 진료 예약 화면 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20150005', '20170010', NULL, NULL, 5, '병원 예약 API 테이블과 화면 설계를 꼼꼼히 해 개발 중 설계 변경이 거의 없었음', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20220005', '20170010', NULL, NULL, 4, '예약 알림 푸시 개발을 일정 안에 안정적으로 마침', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-10-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20200012', '20170010', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 예약 알림 푸시 개발을 마무리함', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20200012', '20220005', NULL, NULL, 4, '처음 맡은 모바일 문진표 업무도 빠르게 익혀 일정 안에 마침', 4, NULL, DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20220012', '20220005', NULL, NULL, 4, NULL, 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20250010', '20220005', NULL, NULL, 5, '병원 예약 API 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20150005', '20220012', NULL, NULL, 4, '설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20170010', '20220012', NULL, NULL, 4, NULL, 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2025-10-20');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', 'PM', '20250010', '20170010', NULL, NULL, 3, '결함 등록은 충실하나 우선순위 구분이 부족했음', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2025-10-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025011', '고객', '20220005', NULL, cc.ContactID, '20170010', 4, '진료 예약 화면 화면이 현업 업무 흐름에 맞게 구성됨', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-10-22' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20170010', '20250010', NULL, NULL, 4, '병원 예약 API 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌', 5, NULL, DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20220005', '20250010', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025011', '동료', '20220008', '20250010', NULL, NULL, 5, '병원 예약 API 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-10-23');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025011', '고객', '20170010', NULL, cc.ContactID, '20170010', 4, '모바일 문진표 오류를 신속하게 원인 분석해 조치함', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-10-24' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025011', '고객', '20220012', NULL, cc.ContactID, '20170010', 5, '기존 업무 방식의 문제점까지 짚어 예약 알림 푸시 개선안을 제안함', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2025-10-28' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
-- P2025012 시설물 관리 정보화전략계획(ISP)
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025012', '동료', '20140005', '20180005', NULL, NULL, 4, '고객 요청의 우선순위를 정리해 줘 무엇부터 할지 분명했음', 3, NULL, DATE '2025-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025012', '동료', '20210004', '20180005', NULL, NULL, 4, '요구사항 정의서를 기한 안에 작성하고 변경 이력도 잘 관리함', 4, NULL, DATE '2025-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025012', 'PM', '20210004', '20140005', NULL, NULL, 4, '현업 담당자와 회의 내용을 바로 정리해 확인받음', 4, '다른 파트와의 협의가 원활했음', DATE '2025-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025012', 'PM', '20180005', '20140005', NULL, NULL, 4, '현행 업무 분석 화면 설계서에 예외 처리 기준까지 적어 개발 문의가 줄었음', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2025-07-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025012', '고객', '20140005', NULL, cc.ContactID, '20140005', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-07-11' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시설관리공단' AND cc.ContactName = '강도윤';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025012', '고객', '20210004', NULL, cc.ContactID, '20140005', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 4, '문의에 빠르게 회신해 줌', DATE '2025-07-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시설관리공단' AND cc.ContactName = '강도윤';
-- P2025013 학습관리시스템(LMS) 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20190015', '20120001', NULL, NULL, 4, '학습 진도 관리 화면 설계서에 예외 처리 기준까지 적어 개발 문의가 줄었음', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2025-08-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20230007', '20120001', NULL, NULL, 4, '과제 제출 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-08-21');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20230013', '20120001', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 과제 제출 개발을 마무리함', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2025-08-25');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20240001', '20120001', NULL, NULL, 4, '학습 진도 관리 개발을 일정 안에 안정적으로 마침', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-08-25');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20160001', '20120001', NULL, NULL, 5, '코드 리뷰를 꾸준히 운영해 통합테스트 결함이 크게 줄었음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-08-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20200002', '20120001', NULL, NULL, 4, '강좌 개설 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-08-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20200004', '20120001', NULL, NULL, 4, '과제 제출 운영 이관 문서를 꼼꼼히 작성함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-08-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025013', 'PM', '20200009', '20120001', NULL, NULL, 4, '강좌 개설 업무 규칙을 사례 중심으로 정리해 설계자가 이해하기 쉬웠음', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2025-08-28');
-- P2025014 배송관제 대시보드 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', '동료', '20160007', '20230010', NULL, NULL, 4, NULL, 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-10-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', '동료', '20250007', '20230010', NULL, NULL, 4, '배송 현황 지도 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, NULL, DATE '2025-10-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', 'PM', '20190002', '20150002', NULL, NULL, 4, '기사별 배송 실적 운영 이관 문서를 꼼꼼히 작성함', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2025-10-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', '동료', '20190013', '20160007', NULL, NULL, 4, NULL, 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', 'PM', '20160007', '20150002', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 기사별 배송 실적 개발을 마무리함', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', 'PM', '20250007', '20150002', NULL, NULL, 4, '처음 맡은 기사별 배송 실적 업무도 빠르게 익혀 일정 안에 마침', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2025-10-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025014', '고객', '20250007', NULL, cc.ContactID, '20150002', 4, '지연 배송 알림 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 5, '회의마다 결정 사항을 정리해 공유해 줘 신뢰가 감', DATE '2025-10-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', 'PM', '20190013', '20150002', NULL, NULL, 3, '개발 관리는 무난하나 변경 요청 반영이 늦어진 때가 있음', 4, '기사별 배송 실적 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', 'PM', '20230010', '20150002', NULL, NULL, 4, '기사별 배송 실적 회귀 테스트를 반복 수행해 오픈 품질을 높임', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2025-10-17');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025014', '동료', '20230010', '20190002', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2025-10-22');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025014', '고객', '20150002', NULL, cc.ContactID, '20150002', 3, '기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-10-23' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025014', '고객', '20190002', NULL, cc.ContactID, '20150002', 4, '배송 현황 지도 화면이 현업 업무 흐름에 맞게 구성됨', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-10-24' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025014', '고객', '20190013', NULL, cc.ContactID, '20150002', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-10-24' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '새롬물류' AND cc.ContactName = '장민석';
-- P2025015 비대면 대출 심사 자동화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20170003', '20190015', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 4, NULL, DATE '2026-01-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20150005', '20170003', NULL, NULL, 4, '신용평가 연계 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20200009', '20210004', NULL, NULL, 4, NULL, 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20250002', '20210004', NULL, NULL, 5, '신용평가 연계 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20170002', '20170003', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 심사 규칙 엔진 개발을 마무리함', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20200009', '20170003', NULL, NULL, 5, '심사 결과 통지 테이블과 화면 설계를 꼼꼼히 해 개발 중 설계 변경이 거의 없었음', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20210004', '20170003', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20170002', '20200009', NULL, NULL, 4, '맡은 심사 규칙 엔진 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, NULL, DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20240003', '20250002', NULL, NULL, 4, '처음 맡은 대출 신청 화면 업무도 빠르게 익혀 일정 안에 마침', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20240003', '20170003', NULL, NULL, 4, '심사 규칙 엔진 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20170003', '20170002', NULL, NULL, 4, NULL, 4, '신용평가 연계 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20190015', '20170002', NULL, NULL, 5, NULL, 5, NULL, DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20200006', '20170002', NULL, NULL, 4, '진척 관리를 꾸준히 해 일정 위험을 미리 알림', 5, NULL, DATE '2026-01-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20190015', '20170003', NULL, NULL, 5, '신용평가 연계 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-01-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025015', '고객', '20170003', NULL, cc.ContactID, '20170003', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2026-01-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025015', '고객', '20200006', NULL, cc.ContactID, '20170003', 5, '심사 결과 통지 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음', 4, '문의에 빠르게 회신해 줌', DATE '2026-01-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20200006', '20170003', NULL, NULL, 5, '개발 표준과 공통 모듈을 먼저 정리해 팀 전체 개발 속도를 높임', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20250002', '20170003', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20150005', '20200006', NULL, NULL, 3, '신용평가 연계 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 3, NULL, DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20170002', '20200006', NULL, NULL, 4, '신용평가 연계 운영 이관 문서를 꼼꼼히 작성함', 5, NULL, DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20250002', '20240003', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20250005', '20200006', NULL, NULL, 5, NULL, 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2026-01-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', 'PM', '20250005', '20170003', NULL, NULL, 4, '심사 규칙 엔진 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-01-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025015', '고객', '20150005', NULL, cc.ContactID, '20170003', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2026-01-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20170002', '20150005', NULL, NULL, 4, NULL, 5, NULL, DATE '2026-01-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025015', '동료', '20210004', '20150005', NULL, NULL, 4, '신용평가 연계 개발을 일정 안에 안정적으로 마침', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-01-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025015', '고객', '20210004', NULL, cc.ContactID, '20170003', 3, '심사 규칙 엔진 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, NULL, DATE '2026-01-22' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한빛캐피탈' AND cc.ContactName = '김영희';
-- P2025016 상품 추천 데이터 마트 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', 'PM', '20180001', '20150005', NULL, NULL, 4, '추천 집계 배치 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2025-11-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', 'PM', '20220001', '20150005', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2025-11-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20150005', '20200004', NULL, NULL, 4, NULL, 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2025-11-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20220001', '20200004', NULL, NULL, 5, NULL, 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-11-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025016', '고객', '20150005', NULL, cc.ContactID, '20150005', 4, '추천 결과 API 오류를 신속하게 원인 분석해 조치함', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-11-11' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '한소희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025016', '고객', '20200004', NULL, cc.ContactID, '20150005', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-11-11' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '한소희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', 'PM', '20200004', '20150005', NULL, NULL, 3, '구매 이력 데이터 마트 기능 일부가 요구사항과 달라 수정이 필요했음', 4, '다른 파트와의 협의가 원활했음', DATE '2025-11-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', 'PM', '20230007', '20150005', NULL, NULL, 4, '처음 맡은 추천 결과 API 업무도 빠르게 익혀 일정 안에 마침', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2025-11-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025016', '고객', '20180001', NULL, cc.ContactID, '20150005', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-11-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '다온커머스' AND cc.ContactName = '한소희';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20200004', '20230007', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2025-11-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20150005', '20180001', NULL, NULL, 5, NULL, 4, '구매 이력 데이터 마트 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2025-11-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20200004', '20180001', NULL, NULL, 4, NULL, 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2025-11-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025016', '동료', '20220001', '20180001', NULL, NULL, 4, '추천 결과 API 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 5, NULL, DATE '2025-11-18');
-- P2025017 공공데이터 개방 포털 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20170009', '20140005', NULL, NULL, 3, '팀원별 업무량 편차를 더 일찍 조정했으면 좋았음', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2025-12-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20190010', '20140005', NULL, NULL, 4, '맡은 데이터셋 등록 화면 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2025-12-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20230001', '20140005', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 5, '오픈 API 관리 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2025-12-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20230013', '20140005', NULL, NULL, 4, '오픈 API 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2025-12-26');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20230001', '20170009', NULL, NULL, 3, '테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2025-12-29');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20240001', '20170009', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, NULL, DATE '2025-12-29');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20240001', '20140005', NULL, NULL, 4, '이용 통계 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '데이터셋 등록 화면 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-12-31');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025017', '고객', '20240001', NULL, cc.ContactID, '20140005', 5, '오픈 API 관리 요구사항을 업무 담당자보다 더 꼼꼼히 챙겨 줌', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2025-12-31' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025017', '고객', '20170009', NULL, cc.ContactID, '20140005', 5, '이용 통계 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2026-01-02' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20170009', '20230013', NULL, NULL, 4, '개발 범위와 일정을 현실적으로 조정해 무리 없이 마무리함', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-01-02');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025017', '고객', '20190010', NULL, cc.ContactID, '20140005', 3, '기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움', 4, '문의에 빠르게 회신해 줌', DATE '2026-01-05' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', 'PM', '20210014', '20140005', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2026-01-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20210014', '20230001', NULL, NULL, 4, '오픈 API 관리 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20240001', '20230001', NULL, NULL, 3, '오픈 API 관리 기능 일부가 요구사항과 달라 수정이 필요했음', 4, '데이터셋 등록 화면 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20170009', '20240001', NULL, NULL, 4, NULL, 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20190010', '20210014', NULL, NULL, 5, '까다로운 데이터셋 등록 화면 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20210014', '20240001', NULL, NULL, 4, '이용 통계 개발을 일정 안에 안정적으로 마침', 5, NULL, DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025017', '동료', '20230001', '20210014', NULL, NULL, 4, NULL, 5, '오픈 API 관리 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-01-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025017', '고객', '20140005', NULL, cc.ContactID, '20140005', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2026-01-09' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
-- P2025018 영업 실적 보고 자동화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', 'PM', '20250012', '20180005', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '다른 파트와의 협의가 원활했음', DATE '2025-09-29');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', 'PM', '20220014', '20180005', NULL, NULL, 4, '실적 데이터 마트 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2025-09-30');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025018', '고객', '20180005', NULL, cc.ContactID, '20180005', 5, '오픈 이후 안정화 대응이 빨라 업무 공백이 없었음', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2025-10-01' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025018', '고객', '20220014', NULL, cc.ContactID, '20180005', 3, '실적 데이터 마트 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, NULL, DATE '2025-10-01' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', 'PM', '20200011', '20180005', NULL, NULL, 3, '테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2025-10-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', '동료', '20180005', '20220014', NULL, NULL, 4, NULL, 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', '동료', '20200011', '20220014', NULL, NULL, 5, '영업 보고서 화면 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 5, NULL, DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025018', '동료', '20250012', '20220014', NULL, NULL, 4, NULL, 5, NULL, DATE '2025-10-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025018', '고객', '20250012', NULL, cc.ContactID, '20180005', 4, '실적 집계 배치 관련 문의에 정확하게 답변해 줌', 4, NULL, DATE '2025-10-16' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
-- P2025019 학사정보시스템 안정화·유지보수
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', 'PM', '20230009', '20190007', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 학적 데이터 정비 개발을 마무리함', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2026-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', '동료', '20190007', '20210010', NULL, NULL, 4, NULL, 3, NULL, DATE '2026-09-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', 'PM', '20190009', '20190007', NULL, NULL, 4, '성적 처리 지원 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025019', '고객', '20190007', NULL, cc.ContactID, '20190007', 4, '학적 데이터 정비 오류를 신속하게 원인 분석해 조치함', 4, NULL, DATE '2026-09-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '도담대학교' AND cc.ContactName = '유혜원';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', 'PM', '20210010', '20190007', NULL, NULL, 5, '학적 데이터 정비 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', '동료', '20190007', '20190009', NULL, NULL, 4, NULL, 4, NULL, DATE '2026-09-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025019', '동료', '20210010', '20190009', NULL, NULL, 5, '성적 처리 지원 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2026-09-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025019', '고객', '20190009', NULL, cc.ContactID, '20190007', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2026-09-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '도담대학교' AND cc.ContactName = '유혜원';
-- P2025020 전자결재·문서관리 연계
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', 'PM', '20160006', '20130003', NULL, NULL, 4, '감사 추적 로그 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', 'PM', '20210002', '20130003', NULL, NULL, 4, '결재 연계 인터페이스 운영 이관 문서를 꼼꼼히 작성함', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2026-01-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', '동료', '20130003', '20160006', NULL, NULL, 4, '고객 요청의 우선순위를 정리해 줘 무엇부터 할지 분명했음', 5, NULL, DATE '2026-01-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', '동료', '20200011', '20160006', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-01-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', '동료', '20210002', '20160006', NULL, NULL, 5, '결재 연계 인터페이스 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-01-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025020', 'PM', '20200011', '20130003', NULL, NULL, 3, '문서 버전 관리 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2026-01-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025020', '고객', '20130003', NULL, cc.ContactID, '20130003', 4, '결재 연계 인터페이스 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 5, '보고가 명확하고 현업 담당자와의 소통이 매우 원활함', DATE '2026-01-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025020', '고객', '20210002', NULL, cc.ContactID, '20130003', 4, '결재 연계 인터페이스 관련 문의에 정확하게 답변해 줌', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2026-01-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '청솔제약' AND cc.ContactName = '권나연';
-- P2025021 민원 안내 챗봇 시범 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20170005', '20180007', NULL, NULL, 4, NULL, 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2025-12-03');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20220002', '20180007', NULL, NULL, 4, '설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함', 4, NULL, DATE '2025-12-03');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', 'PM', '20180007', '20120001', NULL, NULL, 4, '상담 이력 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2025-12-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', 'PM', '20220002', '20120001', NULL, NULL, 4, '챗봇 상담 화면 화면 설계서에 예외 처리 기준까지 적어 개발 문의가 줄었음', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2025-12-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20120001', '20170005', NULL, NULL, 5, '무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌', 4, '상담 이력 관리 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2025-12-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20180007', '20170005', NULL, NULL, 5, '까다로운 질의응답 시나리오 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2025-12-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20220002', '20170005', NULL, NULL, 4, '챗봇 상담 화면 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2025-12-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', 'PM', '20170005', '20120001', NULL, NULL, 5, '현업 인터뷰를 체계적으로 진행해 요구사항 누락이 거의 없었음', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2025-12-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20120001', '20220002', NULL, NULL, 4, '이슈가 생기면 먼저 나서서 고객과 협의함', 4, NULL, DATE '2025-12-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20170005', '20220002', NULL, NULL, 3, NULL, 5, NULL, DATE '2025-12-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025021', '동료', '20180007', '20220002', NULL, NULL, 4, '챗봇 상담 화면 개발을 일정 안에 안정적으로 마침', 4, NULL, DATE '2025-12-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025021', '고객', '20180007', NULL, cc.ContactID, '20120001', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2025-12-15' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025021', '고객', '20220002', NULL, cc.ContactID, '20120001', 4, '질의응답 시나리오 오류를 신속하게 원인 분석해 조치함', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2025-12-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025021', '고객', '20120001', NULL, cc.ContactID, '20120001', 4, '질의응답 시나리오 화면이 현업 업무 흐름에 맞게 구성됨', 5, '어려운 요청도 가능한 대안을 먼저 제시해 줘 협의가 수월했음', DATE '2025-12-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '가람시청' AND cc.ContactName = '임성규';
-- P2025022 설비자산관리(EAM) 시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20220012', '20150002', NULL, NULL, 4, '설비 대장 관리 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2026-07-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20220014', '20150002', NULL, NULL, 3, '예방 정비 계획 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2026-07-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20190002', '20150002', NULL, NULL, 4, '자재 재고 연계 테이블 설계 변경 이력을 잘 관리함', 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2026-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20150002', '20220012', NULL, NULL, 4, '예방 정비 계획 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌', 4, NULL, DATE '2026-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20210008', '20220012', NULL, NULL, 4, '자재 재고 연계 업무 규칙을 사례 중심으로 정리해 설계자가 이해하기 쉬웠음', 5, NULL, DATE '2026-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20230010', '20220012', NULL, NULL, 5, '자재 재고 연계 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 4, NULL, DATE '2026-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20180005', '20150002', NULL, NULL, 5, '개발 표준과 공통 모듈을 먼저 정리해 팀 전체 개발 속도를 높임', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20210008', '20150002', NULL, NULL, 3, '요구사항 정리는 마쳤으나 일부 항목이 모호해 설계 단계에서 다시 확인함', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20240012', '20150002', NULL, NULL, 4, '맡은 자재 재고 연계 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20170005', '20230010', NULL, NULL, 4, '설비 대장 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, NULL, DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20220014', '20230010', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20220014', '20250003', NULL, NULL, 4, '처음 맡은 설비 대장 관리 업무도 빠르게 익혀 일정 안에 마침', 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20170005', '20150002', NULL, NULL, 3, '설비 대장 관리 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20180007', '20150002', NULL, NULL, 4, '설비 대장 관리 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '다른 파트와의 협의가 원활했음', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20200011', '20150002', NULL, NULL, 4, '설비 대장 관리 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20250003', '20150002', NULL, NULL, 5, '까다로운 설비 대장 관리 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', 'PM', '20230010', '20150002', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20220012', '20190002', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 작업 지시 모바일 앱 개발을 마무리함', 5, NULL, DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20240012', '20190002', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025022', '고객', '20170005', NULL, cc.ContactID, '20150002', 4, '작업 지시 모바일 앱 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 5, '보고가 명확하고 현업 담당자와의 소통이 매우 원활함', DATE '2026-07-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한울에너지' AND cc.ContactName = '송태경';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20150002', '20220014', NULL, NULL, 4, NULL, 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-07-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20180005', '20220014', NULL, NULL, 4, '신규 인원의 개발 환경 구성과 온보딩을 잘 지원함', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2026-07-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20190002', '20220014', NULL, NULL, 4, NULL, 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-07-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20180007', '20170005', NULL, NULL, 5, '작업 지시 모바일 앱 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 4, '자재 재고 연계 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20180007', '20240012', NULL, NULL, 5, '예방 정비 계획 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20190002', '20170005', NULL, NULL, 4, '자재 재고 연계 화면 설계서에 예외 처리 기준까지 적어 개발 문의가 줄었음', 5, NULL, DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20200011', '20240012', NULL, NULL, 4, '설비 대장 관리 회귀 테스트를 반복 수행해 오픈 품질을 높임', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20220012', '20210008', NULL, NULL, 4, '예방 정비 계획 개발을 일정 안에 안정적으로 마침', 4, NULL, DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20230010', '20170005', NULL, NULL, 4, NULL, 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025022', '동료', '20250003', '20180007', NULL, NULL, 5, '자재 재고 연계 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, NULL, DATE '2026-07-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025022', '고객', '20150002', NULL, cc.ContactID, '20150002', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '요청 사항과 진행 상황을 명확하게 공유함', DATE '2026-07-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한울에너지' AND cc.ContactName = '송태경';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025022', '고객', '20180005', NULL, cc.ContactID, '20150002', 4, '자재 재고 연계 관련 문의에 정확하게 답변해 줌', 4, NULL, DATE '2026-07-20' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한울에너지' AND cc.ContactName = '송태경';
-- P2025023 생산관리(MES) 구축 2단계
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20220002', '20210016', NULL, NULL, 5, '생산 현황판 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-05-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20230007', '20210016', NULL, NULL, 5, '생산 현황판 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, NULL, DATE '2026-05-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20170004', '20160005', NULL, NULL, 3, '원자재 입고 검사 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-05-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20200005', '20160005', NULL, NULL, 4, '처음 맡은 원자재 입고 검사 업무도 빠르게 익혀 일정 안에 마침', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2026-05-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20200009', '20160005', NULL, NULL, 4, '요구사항 정의서를 기한 안에 작성하고 변경 이력도 잘 관리함', 5, '원자재 입고 검사 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2026-05-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20220002', '20160005', NULL, NULL, 4, '원자재 입고 검사 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2026-05-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20230007', '20160005', NULL, NULL, 4, '원자재 입고 검사 개발을 일정 안에 안정적으로 마침', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2026-05-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20240010', '20220002', NULL, NULL, 4, NULL, 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2026-05-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20180011', '20160005', NULL, NULL, 4, '진척 관리를 꾸준히 해 일정 위험을 미리 알림', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2026-05-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20210016', '20160005', NULL, NULL, 4, '설비 보전 관리 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-05-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20170004', '20200005', NULL, NULL, 4, NULL, 4, '원자재 입고 검사 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2026-05-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20160005', '20170004', NULL, NULL, 4, '원자재 입고 검사 일정이 밀릴 때 인력을 재배치해 부담을 나눠 줌', 4, '다른 파트와의 협의가 원활했음', DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20200009', '20170004', NULL, NULL, 4, '설비 보전 관리 업무 규칙을 사례 중심으로 정리해 설계자가 이해하기 쉬웠음', 5, NULL, DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20200009', '20180011', NULL, NULL, 3, NULL, 5, NULL, DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20210015', '20180011', NULL, NULL, 4, NULL, 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20210016', '20170004', NULL, NULL, 5, NULL, 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20240010', '20180011', NULL, NULL, 4, NULL, 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2026-05-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20210015', '20160005', NULL, NULL, 5, '품질 검사 실적 경계값과 예외 경로까지 테스트해 운영 결함을 크게 줄임', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', 'PM', '20240010', '20160005', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 설비 보전 관리 개발을 마무리함', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025023', '고객', '20180011', NULL, cc.ContactID, '20160005', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 5, '현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄', DATE '2026-05-15' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20160005', '20230007', NULL, NULL, 4, NULL, 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20170004', '20230007', NULL, NULL, 4, NULL, 4, NULL, DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20200005', '20210015', NULL, NULL, 4, '맡은 생산 현황판 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, NULL, DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20210015', '20230007', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 3, NULL, DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20230007', '20210015', NULL, NULL, 5, '까다로운 품질 검사 실적 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2026-05-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20160005', '20200009', NULL, NULL, 4, '주간 회의에서 팀원 의견을 듣고 일정에 반영해 줌', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2026-05-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20170004', '20200009', NULL, NULL, 4, NULL, 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2026-05-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025023', '동료', '20210016', '20200009', NULL, NULL, 4, NULL, 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2026-05-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025023', '고객', '20170004', NULL, cc.ContactID, '20160005', 4, '생산 현황판 사용자 교육 자료를 알기 쉽게 만들어 현업 적응이 빨랐음', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2026-05-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025023', '고객', '20160005', NULL, cc.ContactID, '20160005', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 3, '진행 상황 공유가 조금 더 자주 있었으면 함', DATE '2026-05-22' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '동진정밀' AND cc.ContactName = '조현석';
-- P2025024 원무·수납 시스템 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', 'PM', '20190007', '20170010', NULL, NULL, 5, '코드 리뷰를 꾸준히 운영해 통합테스트 결함이 크게 줄었음', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2026-02-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', '동료', '20200004', '20250010', NULL, NULL, 3, '외래 수납 화면 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-02-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', 'PM', '20160007', '20170010', NULL, NULL, 4, '실손보험 청구 연계 운영 이관 문서를 꼼꼼히 작성함', 3, '바쁠 때 응답이 늦어 일정 확인이 어려웠던 적이 있음', DATE '2026-02-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', 'PM', '20190013', '20170010', NULL, NULL, 4, '진료비 정산 배치 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-02-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', 'PM', '20200004', '20170010', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2026-02-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', 'PM', '20250010', '20170010', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-02-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025024', '고객', '20190007', NULL, cc.ContactID, '20170010', 3, '요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음', 4, '문의에 빠르게 회신해 줌', DATE '2026-02-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '배동건';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025024', '고객', '20190013', NULL, cc.ContactID, '20170010', 3, '기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2026-02-12' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '배동건';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', '동료', '20170010', '20200004', NULL, NULL, 3, NULL, 4, NULL, DATE '2026-02-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025024', '고객', '20170010', NULL, cc.ContactID, '20170010', 5, '현업 요구를 정확히 이해하고 외래 수납 화면에 반영해 현업 만족도가 높았음', 4, NULL, DATE '2026-02-20' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '배동건';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025024', '동료', '20250010', '20160007', NULL, NULL, 4, '외래 수납 화면 회귀 테스트를 반복 수행해 오픈 품질을 높임', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-02-20');
-- P2025025 모바일뱅킹 앱 리뉴얼
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20220008', '20140007', NULL, NULL, 4, '맡은 앱 보안 모듈 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, '앱 보안 모듈 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20210008', '20180002', NULL, NULL, 5, '계좌 이체 화면 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, NULL, DATE '2026-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20220008', '20180002', NULL, NULL, 4, '간편 로그인 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20250015', '20180002', NULL, NULL, 4, NULL, 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2026-06-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20180002', '20140007', NULL, NULL, 4, '간편 로그인 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2026-06-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20180001', '20250012', NULL, NULL, 3, '팀원별 업무량 편차를 더 일찍 조정했으면 좋았음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2026-06-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20180002', '20220008', NULL, NULL, 4, '비대면 계좌 개설 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2026-06-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20200012', '20250012', NULL, NULL, 4, '설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함', 5, '비대면 계좌 개설 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2026-06-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20250015', '20220008', NULL, NULL, 4, '간편 로그인 개발을 일정 안에 안정적으로 마침', 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2026-06-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20220005', '20140007', NULL, NULL, 5, '비대면 계좌 개설 업무 흐름을 빠르게 파악해 요구사항을 명확하게 정리함', 4, '간편 로그인 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20180002', '20230001', NULL, NULL, 4, '맡은 계좌 이체 화면 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, NULL, DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20210008', '20200012', NULL, NULL, 4, '앱 보안 모듈 개발을 일정 안에 안정적으로 마침', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20220008', '20200012', NULL, NULL, 4, '처음 맡은 비대면 계좌 개설 업무도 빠르게 익혀 일정 안에 마침', 4, '앱 보안 모듈 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20220008', '20230001', NULL, NULL, 5, '까다로운 비대면 계좌 개설 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20250015', '20230001', NULL, NULL, 5, NULL, 4, NULL, DATE '2026-06-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20200012', '20140007', NULL, NULL, 4, '비대면 계좌 개설 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2026-06-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20180001', '20140007', NULL, NULL, 4, '간편 로그인 설계 방향을 잡고 팀원 질의에 빠르게 답함', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2026-06-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20250015', '20140007', NULL, NULL, 4, '간편 로그인 운영 이관 문서를 꼼꼼히 작성함', 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2026-06-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20230001', '20140007', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-06-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', '동료', '20140007', '20250015', NULL, NULL, 5, '무리한 일정 요청을 고객과 잘 조율해 팀을 보호해 줌', 3, NULL, DATE '2026-06-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20210008', '20140007', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 계좌 이체 화면 개발을 마무리함', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2026-06-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025025', 'PM', '20250012', '20140007', NULL, NULL, 4, '앱 보안 모듈 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2026-06-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025025', '고객', '20140007', NULL, cc.ContactID, '20140007', 3, '간편 로그인 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2026-06-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '정해성';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025025', '고객', '20220008', NULL, cc.ContactID, '20140007', 5, '오픈 이후 안정화 대응이 빨라 업무 공백이 없었음', 4, NULL, DATE '2026-06-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '정해성';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025025', '고객', '20250012', NULL, cc.ContactID, '20140007', 3, '기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2026-06-19' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '정해성';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025025', '고객', '20180001', NULL, cc.ContactID, '20140007', 3, '요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음', 5, '현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄', DATE '2026-06-22' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '세운저축은행' AND cc.ContactName = '정해성';
-- P2025026 통합 회원·포인트 시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20170009', '20120001', NULL, NULL, 4, '신규 인원의 개발 환경 구성과 온보딩을 잘 지원함', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20200009', '20120001', NULL, NULL, 4, '포인트 적립·사용 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20210016', '20120001', NULL, NULL, 3, '통합 회원 가입 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20260002', '20260004', NULL, NULL, 4, NULL, 5, '통합 회원 가입 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20170009', '20160006', NULL, NULL, 4, NULL, 5, '포인트 적립·사용 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20170009', '20210016', NULL, NULL, 5, '기술 이슈를 앞서 해결해 팀원들이 막힘 없이 통합 회원 가입 개발을 진행함', 3, NULL, DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20200009', '20210016', NULL, NULL, 4, '처음 맡은 회원 등급 산정 배치 업무도 빠르게 익혀 일정 안에 마침', 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20250005', '20160006', NULL, NULL, 5, '까다로운 제휴사 포인트 연동 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '다른 사람의 의견을 끝까지 듣고 자기 생각을 정리해 말함', DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20260004', '20210016', NULL, NULL, 4, '맡은 통합 회원 가입 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, NULL, DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20160006', '20120001', NULL, NULL, 4, '제휴사 포인트 연동 테이블 설계 변경 이력을 잘 관리함', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2026-08-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20260002', '20120001', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 통합 회원 가입 개발을 마무리함', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2026-08-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20120001', '20220001', NULL, NULL, 3, '업무 지시가 자주 바뀌어 혼선이 있었던 때가 있음', 5, NULL, DATE '2026-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20200009', '20220001', NULL, NULL, 5, '통합 회원 가입 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2026-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20260004', '20220001', NULL, NULL, 4, NULL, 5, '현업 담당자와 직접 일정을 조율해 불필요한 대기 시간이 없었음', DATE '2026-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20250005', '20120001', NULL, NULL, 3, '포인트 적립·사용 기능 일부가 요구사항과 달라 수정이 필요했음', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2026-08-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20260004', '20120001', NULL, NULL, 4, '제휴사 포인트 연동 운영 이관 문서를 꼼꼼히 작성함', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-08-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', 'PM', '20220001', '20120001', NULL, NULL, 4, '테스트 결과와 결함 내역을 정리해 개발자에게 빠르게 전달함', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2026-08-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025026', '고객', '20200009', NULL, cc.ContactID, '20120001', 4, '요청한 기능을 기한 안에 반영하고 결과물 품질도 안정적임', 4, '현업 담당자를 존중하는 태도로 응대함', DATE '2026-08-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025026', '고객', '20120001', NULL, cc.ContactID, '20120001', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 5, '보고가 명확하고 현업 담당자와의 소통이 매우 원활함', DATE '2026-08-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20120001', '20200009', NULL, NULL, 3, '업무 지시가 자주 바뀌어 혼선이 있었던 때가 있음', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2026-08-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20220001', '20250005', NULL, NULL, 3, '결함 등록은 충실하나 우선순위 구분이 부족했음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2026-08-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20260004', '20250005', NULL, NULL, 4, NULL, 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2026-08-18');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20160006', '20260002', NULL, NULL, 4, '설계 산출물을 표준에 맞게 작성하고 개발자 질의에 빠르게 답함', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2026-08-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20210016', '20170009', NULL, NULL, 4, '제휴사 포인트 연동 개발을 일정 안에 안정적으로 마침', 5, NULL, DATE '2026-08-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20210016', '20260002', NULL, NULL, 5, '제휴사 포인트 연동 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 5, NULL, DATE '2026-08-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2025026', '동료', '20250005', '20260002', NULL, NULL, 4, '회원 등급 산정 배치 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, '팀원과 고객 사이에서 의견을 잘 조율하고 회의 내용을 빠르게 공유함', DATE '2026-08-19');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2025026', '고객', '20170009', NULL, cc.ContactID, '20120001', 3, '회원 등급 산정 배치 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2026-08-20' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '온누리마트' AND cc.ContactName = '문지아';
-- P2026004 학습관리시스템(LMS) 2차 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20150008', '20210014', NULL, NULL, 4, '이슈가 생기면 먼저 나서서 고객과 협의함', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20200004', '20210014', NULL, NULL, 4, NULL, 4, NULL, DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20250007', '20210014', NULL, NULL, 5, '수료증 발급 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-08-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20200004', '20160007', NULL, NULL, 4, NULL, 5, NULL, DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20210014', '20160007', NULL, NULL, 3, '수료증 발급 기능 일부가 요구사항과 달라 수정이 필요했음', 4, NULL, DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20210014', '20190002', NULL, NULL, 4, '처음 맡은 수료증 발급 업무도 빠르게 익혀 일정 안에 마침', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20250002', '20190002', NULL, NULL, 3, '강좌 개설 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴', 4, NULL, DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20250007', '20160007', NULL, NULL, 4, '수료증 발급 운영 이관 문서를 꼼꼼히 작성함', 4, '학습 진도 관리 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-08-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20160007', '20150008', NULL, NULL, 3, '수료증 발급 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-08-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20210004', '20150008', NULL, NULL, 5, '강좌 개설 업무 흐름을 빠르게 파악해 요구사항을 명확하게 정리함', 3, '말로는 잘 공유하지만 문서로 남기는 부분이 부족함', DATE '2026-08-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20210014', '20150008', NULL, NULL, 4, '학습 진도 관리 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 5, '다른 팀원의 일까지 살피며 먼저 도움을 제안함', DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026004', '고객', '20150008', NULL, cc.ContactID, '20150008', 3, '학습 진도 관리 일부 기능이 오픈 직전에 수정되어 현업 확인 시간이 부족했음', 4, '문의에 빠르게 회신해 줌', DATE '2026-08-11' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '미르교육' AND cc.ContactName = '안소율';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20160007', '20250007', NULL, NULL, 4, NULL, 4, NULL, DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20200004', '20250007', NULL, NULL, 4, NULL, 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20210004', '20200004', NULL, NULL, 4, NULL, 4, NULL, DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20210014', '20200004', NULL, NULL, 4, '강좌 개설 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 5, NULL, DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20210014', '20250007', NULL, NULL, 4, '맡은 과제 제출·채점 기능을 요구사항대로 구현했고 결함 수정도 빠름', 5, NULL, DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', '동료', '20250007', '20200004', NULL, NULL, 2, '과제 제출·채점 개발이 두 차례 지연되어 다른 인원이 일부를 나눠 맡음', 5, NULL, DATE '2026-08-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20250007', '20150008', NULL, NULL, 4, '학습 진도 관리 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 5, '수료증 발급 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-08-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20200004', '20150008', NULL, NULL, 4, '강좌 개설 테이블 설계 변경 이력을 잘 관리함', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-08-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20250002', '20150008', NULL, NULL, 4, '강좌 개설 테스트 케이스를 업무 흐름별로 정리해 누락을 줄임', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2026-08-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026004', 'PM', '20190002', '20150008', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 수료증 발급 개발을 마무리함', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2026-08-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026004', '고객', '20190002', NULL, cc.ContactID, '20150008', 3, '기능은 요구대로 구현됐으나 일부 화면 사용성이 아쉬움', 3, '전문 용어가 많아 현업이 이해하기 어려운 설명이 있었음', DATE '2026-08-14' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '미르교육' AND cc.ContactName = '안소율';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026004', '고객', '20210014', NULL, cc.ContactID, '20150008', 3, '요구사항 해석에 차이가 있어 몇 차례 다시 설명이 필요했음', 4, '현업 의견을 귀담아듣고 대안을 제시함', DATE '2026-08-24' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '미르교육' AND cc.ContactName = '안소율';
-- P2026005 차세대 보험금 청구 시스템 구축
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20160006', '20120001', NULL, NULL, 4, '코드 리뷰 의견을 잘 반영하며 지급 심사 화면 개발을 마무리함', 5, '어려운 상황에서도 차분하게 소통해 팀 분위기를 안정시킴', DATE '2026-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20170002', '20120001', NULL, NULL, 3, '지급 심사 화면 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 3, '필요한 내용은 공유하지만 진행 상황 보고가 늦을 때가 있음', DATE '2026-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20200004', '20120001', NULL, NULL, 4, '지급 결과 알림 개발을 일정 안에 안정적으로 마침', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20210004', '20120001', NULL, NULL, 5, '모바일 청구 접수 테이블과 화면 설계를 꼼꼼히 해 개발 중 설계 변경이 거의 없었음', 4, '문서와 메신저로 작업 내용을 꼼꼼히 남겨 인수인계가 쉬웠음', DATE '2026-09-04');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20150005', '20200004', NULL, NULL, 4, '지급 결과 알림 기술 검토를 먼저 해 개발 방향을 빨리 정함', 3, '문제를 혼자 해결하려다 공유가 늦어진 적이 있음', DATE '2026-09-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20250010', '20200004', NULL, NULL, 3, '지급 결과 알림 테스트 범위를 일부 놓쳐 오픈 후 결함이 나옴', 5, NULL, DATE '2026-09-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20250010', '20120001', NULL, NULL, 3, '테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임', 4, '청구 서류 OCR 연계 변경 사항을 관련 담당자에게 빠짐없이 알림', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026005', '고객', '20170002', NULL, cc.ContactID, '20120001', 4, '모바일 청구 접수 오류를 신속하게 원인 분석해 조치함', 5, '현업 부서마다 다른 의견을 잘 정리해 합의를 이끌어 냄', DATE '2026-09-09' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '최지은';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20120001', '20200006', NULL, NULL, 5, '팀원 의견을 잘 듣고 고객 요청을 정리해 전달해 줘 일하기 편했음', 5, NULL, DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20120001', '20250010', NULL, NULL, 4, '고객 요청의 우선순위를 정리해 줘 무엇부터 할지 분명했음', 5, NULL, DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20150005', '20190013', NULL, NULL, 3, '개발 관리는 무난하나 변경 요청 반영이 늦어진 때가 있음', 4, '이견이 있을 때도 근거를 들어 차분히 설명함', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20150005', '20210004', NULL, NULL, 4, '개발 범위와 일정을 현실적으로 조정해 무리 없이 마무리함', 4, NULL, DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160006', '20150005', NULL, NULL, 4, '처음 맡은 지급 결과 알림 업무도 빠르게 익혀 일정 안에 마침', 3, NULL, DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160006', '20210004', NULL, NULL, 4, '지급 결과 알림 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '요청받은 내용의 의도를 다시 확인하고 작업해 재작업이 적었음', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160006', '20250010', NULL, NULL, 5, '까다로운 모바일 청구 접수 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 5, '지급 심사 화면 관련 쟁점을 현업과 직접 확인해 빠르게 결론을 냄', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20170002', '20150005', NULL, NULL, 4, '지급 심사 화면 단위테스트를 충실히 작성해 수정 이후에도 안정적이었음', 4, '협업 요청에 늘 협조적이고 응답이 빠름', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20200006', '20190013', NULL, NULL, 4, '지급 심사 화면 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 5, '회의록과 결정 사항을 당일에 공유해 모두가 같은 내용을 알고 일할 수 있었음', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20210004', '20150005', NULL, NULL, 5, '데이터 모델을 업무 규칙에 맞게 정규화해 이후 기능 추가가 쉬웠음', 4, '진행 상황을 제때 공유하고 요청에 빠르게 응답함', DATE '2026-09-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20150005', '20120001', NULL, NULL, 4, '진척 관리를 꾸준히 해 일정 위험을 미리 알림', 3, '메신저 응답이 늦어 협업 대기 시간이 생긴 적이 있음', DATE '2026-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026005', '고객', '20120001', NULL, cc.ContactID, '20120001', 4, '일정 변경 요청에도 범위를 조정해 오픈 일정을 지켜 줌', 5, '회의마다 결정 사항을 정리해 공유해 줘 신뢰가 감', DATE '2026-09-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '최지은';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160003', '20170002', NULL, NULL, 3, NULL, 5, NULL, DATE '2026-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160006', '20170002', NULL, NULL, 5, NULL, 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2026-09-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20160003', '20120001', NULL, NULL, 5, '지급 결과 알림 업무 흐름을 빠르게 파악해 요구사항을 명확하게 정리함', 5, '모르는 부분을 적극적으로 묻고 자신이 아는 내용도 팀에 잘 나눔', DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20190013', '20120001', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 3, '작업 내용 기록이 부족해 인수인계에 시간이 걸림', DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20160006', '20190007', NULL, NULL, 4, NULL, 5, '다른 파트 담당자에게 먼저 연락해 연계 이슈를 미리 정리함', DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20200006', '20190007', NULL, NULL, 4, '지급 결과 알림 공통 함수를 정리해 다른 개발자도 재사용할 수 있게 함', 5, NULL, DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20250010', '20190007', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 4, '회의에서 의견을 분명하게 말하고 협업 태도가 좋음', DATE '2026-09-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20190007', '20120001', NULL, NULL, 4, '지급 결과 알림 개발 중 막히는 부분을 빨리 공유해 일정 지연이 없었음', 4, '다른 파트와의 협의가 원활했음', DATE '2026-09-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', 'PM', '20200006', '20120001', NULL, NULL, 4, '모바일 청구 접수 운영 이관 문서를 꼼꼼히 작성함', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2026-09-14');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20190013', '20160003', NULL, NULL, 4, '맡은 청구 서류 OCR 연계 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, '청구 서류 OCR 연계 진행 상황을 주간 회의에서 알기 쉽게 설명함', DATE '2026-09-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026005', '동료', '20210004', '20160003', NULL, NULL, 4, '지급 결과 알림 인터페이스 정의가 명확해 연계 개발이 순조로웠음', 3, '다른 파트와의 협의를 다른 사람에게 미루는 편임', DATE '2026-09-15');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026005', '고객', '20150005', NULL, cc.ContactID, '20120001', 4, '테스트 기간 중 요청한 수정 사항을 빠르게 처리함', 4, '문의에 빠르게 회신해 줌', DATE '2026-09-18' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '한결손해보험' AND cc.ContactName = '최지은';
-- P2026006 병원 통합예약 플랫폼 고도화
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20160003', '20180006', NULL, NULL, 5, '기술 이슈를 앞서 해결해 팀원들이 막힘 없이 다기관 예약 연동 개발을 진행함', 5, NULL, DATE '2026-07-03');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', 'PM', '20160003', '20170003', NULL, NULL, 4, '예약 변경·취소 설계 방향을 잡고 팀원 질의에 빠르게 답함', 4, '다른 파트와의 협의가 원활했음', DATE '2026-07-07');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', 'PM', '20180006', '20170003', NULL, NULL, 3, '테스트 수행은 무난하나 결함 재현 절차 기록이 부족한 편임', 4, '업무를 넘길 때 필요한 내용을 빠짐없이 정리해 전달함', DATE '2026-07-08');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20170003', '20220005', NULL, NULL, 5, NULL, 4, '모르는 부분은 바로 질문해 오해 없이 작업을 진행함', DATE '2026-07-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20170010', '20220005', NULL, NULL, 5, '예약 변경·취소 구현 품질이 높아 통합테스트에서 결함이 거의 나오지 않음', 5, NULL, DATE '2026-07-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20200012', '20220005', NULL, NULL, 3, '다기관 예약 연동 개발 속도는 빠르나 코드 표준을 지키지 않은 부분이 있어 보완함', 5, '의견이 갈릴 때 양쪽 입장을 정리해 합의점을 찾아냄', DATE '2026-07-09');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', 'PM', '20200012', '20170003', NULL, NULL, 3, '예약 변경·취소 개발은 마쳤으나 결함 수정에 시간이 걸린 편임', 4, '이슈를 숨기지 않고 일찍 알려 대응할 시간을 벌어 줌', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', 'PM', '20220005', '20170003', NULL, NULL, 5, '예약 변경·취소 조회 성능 문제를 스스로 찾아 쿼리와 인덱스를 개선함', 4, '고객 문의에 정중하고 정확하게 응대함', DATE '2026-07-10');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026006', '고객', '20220005', NULL, cc.ContactID, '20170003', 5, '오픈 이후 안정화 대응이 빨라 업무 공백이 없었음', 3, NULL, DATE '2026-07-10' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', 'PM', '20170010', '20170003', NULL, NULL, 3, '일정은 맞췄지만 단위테스트가 부족해 통합테스트 결함이 다소 나옴', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20180006', '20160003', NULL, NULL, 4, '결함 재현 절차를 자세히 남겨 수정 시간이 짧아짐', 4, NULL, DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20220005', '20160003', NULL, NULL, 5, '다기관 예약 연동 개발을 일정보다 먼저 마치고 다른 화면 개발까지 지원함', 5, '후배 개발자의 질문에 시간을 내어 차근차근 설명해 줌', DATE '2026-07-13');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20160003', '20170010', NULL, NULL, 5, '개발 표준과 공통 모듈을 먼저 정리해 팀 전체 개발 속도를 높임', 4, '작업 전에 범위를 확인하고 끝나면 결과를 바로 알려 줌', DATE '2026-07-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026006', '동료', '20200012', '20170010', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, NULL, DATE '2026-07-16');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026006', '고객', '20160003', NULL, cc.ContactID, '20170003', 5, '예약 변경·취소 개선으로 실제 업무 처리 시간이 눈에 띄게 줄었음', 4, '주간 보고 내용이 충실하고 이해하기 쉬움', DATE '2026-07-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) SELECT 'P2026006', '고객', '20170003', NULL, cc.ContactID, '20170003', 3, '결과물은 무난하나 문의 응답이 늦을 때가 있었음', 3, NULL, DATE '2026-07-17' FROM CustomerContact cc JOIN Customer c ON c.CustomerID = cc.CustomerID WHERE c.CustomerName = '누리헬스케어' AND cc.ContactName = '정지민';
-- P2026007 WMS 모바일 확장
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20240010', '20170010', NULL, NULL, 5, '까다로운 모바일 입고 검수 로직을 맡아 예외 상황까지 꼼꼼히 처리함', 4, '질문에 성실하게 답하고 필요한 자료를 먼저 공유함', DATE '2026-11-05');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20180011', '20170010', NULL, NULL, 5, '코드 리뷰를 꾸준히 운영해 통합테스트 결함이 크게 줄었음', 4, '다른 파트와의 협의가 원활했음', DATE '2026-11-06');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20210008', '20170010', NULL, NULL, 3, '기본 기능 구현은 무난하나 예외 처리 보완이 필요함', 5, '재고 이동 등록 관련 질문에 늘 친절하게 답해 주어 신규 투입 인원이 빨리 적응함', DATE '2026-11-11');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20210004', '20170010', NULL, NULL, 4, '맡은 재고 이동 등록 기능을 요구사항대로 구현했고 결함 수정도 빠름', 4, '일일 점검 회의에서 막힌 점을 솔직하게 말해 조치가 빨랐음', DATE '2026-11-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20230010', '20170010', NULL, NULL, 5, '통합테스트 시나리오를 빠짐없이 작성해 오픈 전 주요 결함을 대부분 찾아냄', 3, '회의 중 의견 표현이 적어 생각을 파악하기 어려울 때가 있음', DATE '2026-11-12');
INSERT INTO Evaluation (ProjectID, EvaluationType, EvaluateeEmployeeID, EvaluatorEmployeeID, EvaluatorContactID, InputByEmployeeID, WorkScore, WorkComment, CommScore, CommComment, EvaluationDate) VALUES ('P2026007', 'PM', '20230007', '20170010', NULL, NULL, 4, '피킹 지시 앱 운영 이관 문서를 꼼꼼히 작성함', 5, '회의 전에 안건을 미리 정리해 와 논의가 짧고 분명하게 끝남', DATE '2026-11-13');

COMMIT;

SET FEEDBACK ON
PROMPT ============================================================
PROMPT 02_insert_data.sql completed successfully.
PROMPT ============================================================
