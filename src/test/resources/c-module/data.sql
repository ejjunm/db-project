INSERT INTO Employee(EmployeeID,EmployeeName,EmploymentStatus) VALUES ('20240001','관리자','재직'),('20240002','개발자','재직'),('20240003','퇴직자','퇴직'),('20240004','미투입','재직');
-- 로그인 세션 권한은 요청마다 DB 값으로 맞춰지므로(SessionRefreshInterceptor) 테스트 경영진 계정도 DB에 경영진으로 둔다
UPDATE Employee SET AuthLevel = '경영진' WHERE EmployeeID = '20240001';
INSERT INTO Skill(SkillName,Category) VALUES ('Java','언어'),('Spring','프레임워크'),('Oracle','DBMS'),('Git','도구'),('업무분석','기타');
INSERT INTO Customer(CustomerName) VALUES ('한빛금융'),('새롬물류');
INSERT INTO CustomerContact(CustomerID,ContactName,ContactInfo) VALUES (1,'담당자','02-1000-1001');
INSERT INTO Project VALUES ('P2026001','완료 프로젝트',1,DATE '2026-01-01',DATE '2026-06-30',NULL);
INSERT INTO Project VALUES ('P2026002','평가 없는 프로젝트',2,DATE '2026-07-01',DATE '2026-12-31',NULL);
INSERT INTO Participation VALUES ('20240001','P2026001'),('20240002','P2026001'),('20240003','P2026001'),('20240002','P2026002');
INSERT INTO Assignment(EmployeeID,ProjectID,Role,AssignStartDate,AssignEndDate) VALUES
 ('20240001','P2026001','PM',DATE '2026-01-01',DATE '2026-06-30'),
 ('20240002','P2026001','분석가',DATE '2026-01-01',DATE '2026-03-31'),
 ('20240002','P2026001','프로그래머',DATE '2026-04-01',DATE '2026-06-30'),
 ('20240003','P2026001','테스터',DATE '2026-01-01',DATE '2026-06-30'),
 ('20240002','P2026002','PL',DATE '2026-07-01',DATE '2026-12-31');
-- 관리자 본인이 받은 평점 1은 조회 목록과 평균에서 제외되어야 한다.
INSERT INTO Evaluation(ProjectID,EvaluationType,EvaluateeEmployeeID,EvaluatorEmployeeID,EvaluatorContactID,InputByEmployeeID,WorkScore,WorkComment,CommScore,CommComment,EvaluationDate) VALUES
 ('P2026001','동료','20240001','20240002',NULL,NULL,1,'제외되어야 함',1,NULL,DATE '2026-07-01'),
 ('P2026001','동료','20240002','20240003',NULL,NULL,5,'포함되어야 함',3,'협업',DATE '2026-07-02'),
 ('P2026001','고객','20240002',NULL,1,'20240001',4,'고객평가',5,'소통',DATE '2026-07-03'),
 ('P2026001','PM','20240002','20240001',NULL,NULL,4,'PM평가',4,NULL,DATE '2026-07-04');
