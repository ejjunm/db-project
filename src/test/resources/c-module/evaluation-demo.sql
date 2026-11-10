-- Swagger 체험 전용: 기존 조회 샘플과 분리한, 평가가 아직 없는 완료 프로젝트.
INSERT INTO Project VALUES ('P2026003','평가 등록 체험',1,DATE '2026-01-01',DATE '2026-06-30',NULL);
INSERT INTO Participation VALUES ('20240001','P2026003'),('20240002','P2026003');
INSERT INTO Assignment(EmployeeID,ProjectID,Role,AssignStartDate,AssignEndDate) VALUES
 ('20240001','P2026003','PM',DATE '2026-01-01',DATE '2026-06-30'),
 ('20240002','P2026003','프로그래머',DATE '2026-01-01',DATE '2026-06-30');
