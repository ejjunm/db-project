## 1. API 명세

**담당: C — 기준정보·평가·이력 및 공통 처리**

중요도는 최종 시연의 핵심 흐름을 기준으로 작성했다.

**진행 상태 참고**

- 기존 업무 API 12개의 코드는 main에 병합되어 있다.
- 2026-11-03의 C-13·C-17 보완은 main에 반영되어 있다. 11-06에는 C-01 기술 분류, C-17의 공통 날짜 기준을 추가로 맞췄다.
- C-10·11·12·18은 11-06에 구현해 PR #9로 main에 병합했다(11-11).
- **완료**는 main 병합과 Oracle 실DB 확인을 모두 마친 항목이다. Oracle Free 26ai(23.26.3)에 팀 스크립트 00~03으로 DB를 만들고 C API를 직접 호출해 40개 검사를 통과했다(2026-11-14, `main` 0ff82ca). C-02·03 SQL 시연(`database/c/04_skill_demo.sql`)도 같은 DB에서 정상 실행됐다.
- C-02·03: 분담표의 구현 범위에 따라 HTTP API 대신 SQL 시연으로 준비.
- 동시성·총경력 경계·실행계획·화면 통합 시나리오도 2026-11-14에 확인했다. 결과는 `C_Oracle_검증결과.md`에 있다.

| No   | 기능             | Method | URL                                           | 권한                 | 요청                                                   | 응답                                                | 중요도 | 상태   |
| ---- | -------------- | ------ | --------------------------------------------- | ------------------ | ---------------------------------------------------- | ------------------------------------------------- | --- | ---- |
| C-01 | 기술 목록 조회 | GET | `/api/skills` | 로그인 | Query: `category` 선택(기타 포함 5종) | 200 기술 목록: `skillId, skillName, category` | 중 | 완료 |
| C-02 | 기술 등록          | SQL    | —                                             | 경영진 기능을 SQL로 시연    | `skillName, category`                                | 생성된 `SkillID` 확인                                  | 하   | 완료 |
| C-03 | 기술 수정          | SQL    | —                                             | 경영진 기능을 SQL로 시연    | 수정 대상 `SkillID`, 변경값                                 | 변경 결과 확인                                          | 하   | 완료 |
| C-04 | 고객사 목록 조회      | GET    | `/api/customers`                              | 경영진                | 없음                                                   | 200 고객사 목록: `customerId, customerName`            | 상   | 완료 |
| C-05 | 고객사 등록         | POST   | `/api/customers`                              | 경영진                | Body: `customerName`                                 | 201 `{customerId}`                                | 중   | 완료 |
| C-06 | 고객사 수정         | PUT    | `/api/customers/{customerId}`                 | 경영진                | Path: `customerId`; Body: `customerName`             | 204, 본문 없음                                        | 중   | 완료 |
| C-07 | 고객사 담당자 목록     | GET    | `/api/customers/{customerId}/contacts`        | 경영진                | Path: `customerId`                                   | 200 담당자 목록: `contactId, contactName, contactInfo` | 중   | 완료 |
| C-08 | 고객사 담당자 등록     | POST   | `/api/customers/{customerId}/contacts`        | 경영진                | Path: `customerId`; Body: `contactName, contactInfo` | 201 `{contactId}`                                 | 중   | 완료 |
| C-09 | 담당자 수정         | PUT    | `/api/contacts/{contactId}`                   | 경영진                | Path: `contactId`; Body: `contactName, contactInfo`  | 204, 본문 없음                                        | 중   | 완료 |
| C-10 | 프로젝트 참여자 목록 | GET | `/api/projects/{projectId}/members` | 해당 프로젝트 참여자 또는 경영진 | Path: `projectId` | 200 `[{employeeId, employeeName, roles}]` | 상 | 완료 |
| C-11 | 발주처 담당자 조회 | GET | `/api/projects/{projectId}/customer-contacts` | 해당 프로젝트 PM | Path: `projectId` | 200 `[{contactId, contactName}]` | 상 | 완료 |
| C-12 | 고객·PM·동료 평가 등록 | POST | `/api/projects/{projectId}/evaluations` | 로그인 및 유형별 평가 권한 충족 | Path: `projectId`; Body: 아래 필드 | 201 `{evaluationId}` | 상 | 완료 |
| C-13 | 내가 작성·입력한 평가 | GET | `/api/evaluations/me` | 로그인 | 없음. 서버 세션으로 본인 확인 | 200 평가 목록: 프로젝트·유형·피평가자·점수·내용·평가일. 본인이 피평가자인 평가는 제외 | 중 | 완료 |
| C-14 | 평가 결과 조회       | GET    | `/api/evaluations`                            | 경영진                | Query: `employeeId` 또는 `projectId`, `type` 선택        | 200 `{averages, evaluations}`                     | 상   | 완료 |
| C-15 | 내 참여 이력        | GET    | `/api/history/me`                             | 로그인                | 없음. 서버 세션으로 본인 확인                                    | 200 투입 이력 목록: 프로젝트·직무·투입 기간 등                     | 상   | 완료 |
| C-16 | 직원별 참여 이력      | GET    | `/api/history/employees/{employeeId}`         | 경영진                | Path: `employeeId`                                   | 200 투입 이력 목록. 퇴직자 포함                              | 중   | 완료 |
| C-17 | 특정 시점 투입 조회 | GET | `/api/history/assignments` | 경영진 | Query: `date` (`YYYY-MM-DD`), 과거 또는 오늘만 허용 | 200 직원·프로젝트·직무·투입 기간 목록. 미래 날짜는 400 | 중 | 완료 |
| C-18 | 인센티브 기초자료 조회 | GET | `/api/history/incentive` | 경영진 | Query: `from`, `to` (YYYY-MM-DD), 함께 지정 또는 모두 생략 | 200 `{from, to, careerAsOfDate, employees}`. 직원별 투입·총경력·유형별 평가 평균 | 중 | 완료 |

**명세 보충**

- C-02·03은 SQL 시연으로 준비했고 2026-11-14 Oracle에서 실행을 확인했다. 시연 스크립트(`database/c/04_skill_demo.sql`)에는 기술 등록·분류 수정·중복 및 잘못된 분류 검사가 들어 있다.
- C-09는 이름·연락처만 수정한다. 소속 고객사 변경은 포함하지 않는다.
- C-12 요청 필드는 `evaluationType`, `evaluateeEmployeeId`, `evaluatorContactId`, `workScore`, `workComment`, `commScore`, `commComment`이다. `evaluatorContactId`는 고객평가에서만 필수이며 PM·동료평가에는 생략한다. 직원 평가자·대리 입력자는 세션, 평가일은 공통 Clock으로 결정한다. 점수는 필수 1~5 정수, 코멘트는 선택·최대 1000자다.
- C-12는 실제 종료일 다음 날부터 재직 참여자에 대해 등록한다. PM은 PM평가, PM 이외 참여자는 동료평가를 사용한다. 고객평가 대리 입력은 PM만 가능하다. 직원 자기평가는 금지하되 고객이 PM을 평가하고 PM이 입력하는 것은 허용한다. 중복 출처는 409 `DAR-013`이다.
- C-12는 B와 동일한 프로젝트 행 잠금, A의 직원 행 잠금을 사용한다. 평가가 등록되면 B의 기존 평가 존재 검사에 따라 프로젝트 일자 변경이 차단된다.
- B의 발주처 변경 시에도 C의 검사를 연결해 기존 고객평가 담당자의 소속과 어긋나는 변경을 409 `DAR-009`로 차단한다.
- 평가 유형의 실제 코드값은 `고객`, `PM`, `동료`를 사용한다.
- C-13은 본인이 작성하거나 대리 입력한 평가를 조회하되, 본인이 피평가자인 평가는 제외한다(SER-007). PM이 자신에 대한 고객평가를 대리 입력한 경우에도 제외하며 경영진도 동일하게 적용한다.
- C-14는 직원 또는 프로젝트 조건이 필요하며, 둘 다 지정하면 두 조건을 모두 적용한다. 조회자 본인이 받은 평가는 상세와 평균에서 모두 제외한다.
- C-17은 과거 또는 오늘(서버 날짜 기준)만 조회할 수 있다(SFR-005-01). 미래 날짜는 HTTP 400, 오류 코드 `INVALID_INPUT`을 공통 오류 응답으로 반환한다. 투입 시작일과 종료일 당일은 모두 포함한다.
- C-18은 지정 기간과 겹치는 투입 및 해당 직원·프로젝트의 평가 평균을 반환한다. 평가일은 기간 필터로 제한하지 않는다. 총경력은 A의 공통 SQL로 오늘 기준 계산하고 퇴직자는 null이다. 본인이 받은 평가는 평균에서도 제외하며 금액은 계산하지 않는다. 자세한 응답 구조는 `C_개발현황과_연동.md`에 있다.
- 공통 오류 응답은 `{code, message}` 형식이다. 대표 상태는 입력 오류 400, 인증 필요 401, 권한 부족 403, 대상 없음 404, 중복 409이다.

**분담표의 공통 담당 항목 — HTTP API가 아닌 공통 모듈**

| No    | 기능          | 구현 내용                                                                                  | 중요도 | 상태   |
| ----- | ----------- | -------------------------------------------------------------------------------------- | --- | ---- |
| C-공통1 | 프로젝트 초기 세팅  | Java·Spring Boot·MyBatis·Oracle 드라이버 및 Swagger 설정. 기본 설정은 병합됐으며 Oracle 접속 확인 완료(2026-11-14) | 상   | 완료 |
| C-공통2 | 공통 응답·예외 처리 | 성공 상태 코드, `{code, message}` 오류 응답, 공통 예외 처리 및 테스트 API                                  | 상   | 완료   |

---

## 2. 잘 짠 SQL (2개)

### SQL 1 — 평가 유형별 평균 및 건수 조회

**무엇을 하는 SQL인지**

특정 직원이 받은 평가를 고객·PM·동료 유형별로 묶어 평가 건수와 업무·의사소통 점수 평균을 계산한다. 조회자 본인이 받은 평가는 제외한다.

**SQL**

실제 MyBatis 동적 SQL에서 직원별 조회 조건을 적용한 예시다. 문서에서는 Oracle 바인드 변수인 `:변수명`으로 표기했다. `viewerId`는 서버 세션의 직원번호다.

```sql
SELECT
    v.EvaluationType AS evaluationType,
    COUNT(*) AS evaluationCount,
    ROUND(AVG(v.WorkScore), 2) AS workScoreAverage,
    ROUND(AVG(v.CommScore), 2) AS commScoreAverage
FROM Evaluation v
WHERE v.EvaluateeEmployeeID = :employeeId
  AND v.EvaluateeEmployeeID <> :viewerId
GROUP BY v.EvaluationType
ORDER BY v.EvaluationType;
```

**잘 짠 이유**

투입 이력인 `Assignment`와 조인하지 않고 평가 행 자체를 집계하여, 투입 기록이 여러 개인 직원의 평가가 중복 계산되는 문제를 방지했다.
실제 구현에서는 상세 목록과 평균 조회가 동일한 MyBatis 조건을 공유하여, 조회자 본인이 받은 평가를 두 결과에서 일관되게 제외한다.
집계와 반올림을 SQL에서 수행해 애플리케이션에서 별도로 평균을 계산할 필요가 없다.

### SQL 2 — 직원별 프로젝트 투입 이력 조회

**무엇을 하는 SQL인지**

직원의 프로젝트별 직무와 투입 기간을 시간순으로 조회한다. 본인 이력 조회와 경영진의 직원별 이력 조회에서 함께 사용한다.

**SQL**

현재 MyBatis의 공통 조회 구문과 직원별 조건을 합친 형태이며, 바인드 변수는 Oracle 표기로 정리했다.

```sql
SELECT
    a.AssignmentID AS assignmentId,
    a.EmployeeID AS employeeId,
    e.EmployeeName AS employeeName,
    a.ProjectID AS projectId,
    p.ProjectName AS projectName,
    a.Role AS role,
    a.AssignStartDate AS assignStartDate,
    a.AssignEndDate AS assignEndDate
FROM Assignment a
JOIN Employee e
    ON e.EmployeeID = a.EmployeeID
JOIN Project p
    ON p.ProjectID = a.ProjectID
WHERE a.EmployeeID = :employeeId
ORDER BY
    a.AssignStartDate,
    a.AssignEndDate,
    a.ProjectID,
    a.AssignmentID;
```

**잘 짠 이유**

투입 기록별 행을 유지하여, 같은 프로젝트에서 역할이나 기간이 달라진 이력을 빠뜨리지 않는다.
직원명과 프로젝트명을 조인으로 함께 가져와 각 이력마다 추가 조회하는 처리를 피했다.
재직 여부로 제외하지 않아 퇴직자의 과거 이력을 조회할 수 있고, 마지막 정렬 기준에 고유한 투입번호를 넣어 날짜가 같아도 결과 순서를 일정하게 유지한다.

---

## 3. 인덱스

아래 두 인덱스는 **현재 팀 main 브랜치의 DB 생성 스크립트에 이미 정의되어 있다.** C의 SQL과 연결해 선정했으며, 중복으로 새로 생성할 필요는 없다.

| 대상 SQL | 인덱스 (테이블(컬럼))                                                        | 이유                                                                                                                       |
| ------ | -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------ |
| SQL 1  | `IDX_Eval_Evaluatee` — `Evaluation(EvaluateeEmployeeID, ProjectID)`  | 특정 직원의 평가를 찾는 조건과 인덱스 첫 번째 열이 일치한다. 직원·프로젝트를 함께 지정할 때도 활용할 수 있다. 평가번호를 기준으로 하는 PK와는 조회 목적이 다르다.                          |
| SQL 2  | `IDX_Assignment_Participation` — `Assignment(EmployeeID, ProjectID)` | 직원번호로 해당 직원의 투입 기록을 찾는 데 활용할 수 있다. 투입번호 PK만으로 직원별 조회를 지원하는 것보다 적합한 접근 경로를 제공한다. 직원·프로젝트 테이블과의 조인에는 각각의 PK 인덱스를 활용할 수 있다. |

SQL 2의 인덱스에는 날짜 열이 없으므로 기간순 정렬까지 해결하는 것은 아니다. 두 인덱스 모두 실제 Oracle에서의 선택 여부와 성능 개선 정도는 실행계획·측정을 통해 확인할 예정이다.
