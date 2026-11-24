# C 개발 현황과 연동 방법

## 기준과 현재 상태 (2026-11-06)

`origin/main`의 `cb3e9a4`를 `feature/hwiseong`에 반영한 후 C의 남은 4개 API를 추가했다. main에는 A 계정·직원·경력, B 프로젝트·투입, D Oracle DDL 및 React API 연결 코드가 이미 들어 있다.

C 업무 HTTP API는 **17개**다(11-24 팀 요청으로 평가 삭제 추가). C-02·03은 분담표대로 SQL 시연이다. 이 구현은 PR #9로 main에 병합됐고(11-11), 2026-11-14에 `main` 0ff82ca 기준으로 Oracle Free 26ai(23.26.3)에서 C API 40개 검사를 통과했다. 동시성·총경력 경계·실행계획·화면 통합 결과는 `C_Oracle_검증결과.md`에 있다. 실행법은 `C_Swagger_직접테스트.md`를 참고한다.

| 번호 | 메서드·경로 | 권한 | 성공 응답 |
| --- | --- | --- | --- |
| C-01 | GET `/api/skills?category=` | 로그인 | 200 `[{skillId, skillName, category}]` |
| C-04 | GET `/api/customers` | 경영진 | 200 `[{customerId, customerName}]` |
| C-05 | POST `/api/customers` | 경영진 | 201 `{customerId}` |
| C-06 | PUT `/api/customers/{customerId}` | 경영진 | 204 |
| C-07 | GET `/api/customers/{customerId}/contacts` | 경영진 | 200 `[{contactId, contactName, contactInfo}]` |
| C-08 | POST `/api/customers/{customerId}/contacts` | 경영진 | 201 `{contactId}` |
| C-09 | PUT `/api/contacts/{contactId}` | 경영진 | 204 |
| C-10 | GET `/api/projects/{projectId}/members` | 참여자 또는 경영진 | 200 `[{employeeId, employeeName, roles}]` |
| C-11 | GET `/api/projects/{projectId}/customer-contacts` | 해당 프로젝트 PM | 200 `[{contactId, contactName}]` |
| C-12 | POST `/api/projects/{projectId}/evaluations` | 유형별 평가 권한 | 201 `{evaluationId}` |
| C-13 | GET `/api/evaluations/me` | 로그인 | 200 본인이 작성·입력한 평가 배열(본인이 받은 평가 제외) |
| C-14 | GET `/api/evaluations?employeeId=&projectId=&type=` | 경영진 | 200 `{averages, evaluations}` |
| C-14 추가 | DELETE `/api/evaluations/{evaluationId}` | 경영진 | 204. 잘못 등록된 평가 삭제, 목록·평균에서 함께 빠짐. 본인이 받은 평가·없는 평가는 404 |
| C-15 | GET `/api/history/me` | 로그인 | 200 본인 투입 이력 배열 (C-15~17 각 행에 프로젝트 실제 종료일 `projectActualEndDate` 포함) |
| C-16 | GET `/api/history/employees/{employeeId}` | 경영진 | 200 투입 이력 배열(퇴직자 포함) |
| C-17 | GET `/api/history/assignments?date=YYYY-MM-DD` | 경영진 | 200 지정일 투입 배열(과거·오늘) |
| C-18 | GET `/api/history/incentive?from=YYYY-MM-DD&to=YYYY-MM-DD` | 경영진 | 200 `{from, to, careerAsOfDate, employees}` |

## 공통 규칙

- 성공 응답은 위 본문 그대로다. 오류는 `{code, message}`다. 입력 오류 400, 로그인 필요 401, 권한 부족 403, 대상 없음 404, 현재 상태·중복 충돌 409를 사용한다.
- A의 `LoginSession` / `SessionUser`를 그대로 사용한다. 세션 값은 요청마다 DB의 현재 권한·재직 상태로 맞춰진다(`SessionRefreshInterceptor`, 퇴직이면 세션 종료). 요청이나 브라우저 저장소의 직원번호·권한으로 인증하지 않는다. 기존 raw 세션 키 `employeeId` / `authLevel`은 사용하지 않는다.
- 숫자 ID는 1~9999999999, 직원번호는 숫자 8자리, 프로젝트번호는 `P` + 숫자 7자리다. 선택 Query를 사용하지 않을 때는 생략한다.
- 고객사명은 필수·최대 100자, 담당자명은 필수·최대 50자, 연락처는 선택·최대 100자다. 고객사명 중복은 409 `DAR-022`다. 담당자 수정은 이름·연락처만 바꾼다.
- 기술 분류는 최신 DDL/코드 정의서의 `언어`, `프레임워크`, `DBMS`, `도구`, `기타`이며 DB에서는 필수다.
- C-13·14·18은 경영진에게도 본인이 받은 평가를 노출하지 않는다(SER-007). 평균에서도 제외한다. 평가 삭제도 같은 이유로 본인이 받은 평가는 대상이 아니다.
- C-17의 과거/오늘 판정은 A/B와 같은 `Clock`(Asia/Seoul)을 사용한다. 시작일·종료일 당일을 포함한다.

## C-10·11: 평가 화면의 선택 대상

C-10은 과거 참여까지 포함하되 퇴직자는 평가 대상이 아니므로 뺀다(DAR-009, AS-12). 여러 직무는 한 직원의 `roles` 배열로 묶고 재투입으로 같은 직무가 반복되어도 한 번만 표시한다. `employeeId`를 평가 등록의 `evaluateeEmployeeId`로 사용한다.

C-11은 프로젝트 발주처 소속 담당자만 반환한다. 경영진이어도 그 프로젝트의 PM이 아니면 403이다. 고객에게 로그인 계정을 만드는 기능은 없다.

## C-12: 평가 등록

```json
{
  "evaluationType": "고객",
  "evaluateeEmployeeId": "20240002",
  "evaluatorContactId": 1,
  "workScore": 4,
  "workComment": "업무 수행이 원활했습니다.",
  "commScore": 5,
  "commComment": "소통이 좋았습니다."
}
```

- 유형 값은 `고객`, `PM`, `동료`다. 두 점수는 각각 필수인 1~5 정수, 코멘트는 선택·최대 1000자다. 소수를 정수로 자동 절삭하지 않는다.
- 고객평가: PM이 입력하고 `evaluatorContactId`가 필수다. 실제 평가자는 고객사 담당자, 입력자는 세션의 PM이다. 고객이 PM을 평가하고 PM이 대리 입력하는 것도 허용한다.
- PM평가: PM만 다른 참여자에게 등록한다. 동료평가: PM 이외 참여자만 다른 참여자에게 등록하며 PM도 평가할 수 있다.
- PM·동료평가에는 `evaluatorContactId`를 생략한다. 직원 평가자·입력자·평가일·평가번호를 요청에 직접 넣으면 400이다.
- 피평가자 및 직원 평가자/입력자는 프로젝트 참여자이며 재직 중이어야 한다. 서로의 투입 기간이 겹쳐야 한다는 조건은 없다.
- 실제 종료일 `NVL(SuspendDate, EndDate)` 다음 날부터 등록한다. 종료일 당일은 409 `DAR-014`다. 평가일은 서버의 오늘이다.
- 같은 프로젝트·유형·평가자·피평가자의 재등록은 409 `DAR-013`이다. 직무마다 평가를 추가하지 않는다.

### A/B 연동과 동시성

- B의 `AssignmentRuleService.isParticipant/isProjectManager`, `ProjectRuleService.isProjectCustomerContact`를 재사용한다.
- C 등록은 B 일자 변경과 같은 Project 행을 잠근다(`ProjectRuleService.lockActualEndDate`). B의 `ProjectService`·`SuspensionService`가 `EvaluationService.existsByProject`를 직접 호출하므로 평가 등록 후 프로젝트 일자 변경을 차단한다.
- B의 발주처 변경에도 C의 기존 고객평가 검사를 연결했다. 기존 평가 담당자가 새 발주처 소속이 아니게 되는 변경은 409 `DAR-009`다. 같은 발주처의 이름 변경이나 고객평가가 없는 프로젝트의 발주처 변경은 허용한다.
- A의 직원 잠금 조회를 `EmployeeService.lockActive`로 재사용한다. 평가 등록 중 퇴직 처리가 끼어들지 않도록 확인부터 INSERT까지 같은 트랜잭션에서 처리한다. 여러 직원은 직원번호 순서로 잠근다.
- 동일 프로젝트의 등록을 직렬화한 뒤 출처 중복을 검사하고 DB의 `UQ_Evaluation_Source`도 유지한다. 추가 중복 인덱스는 만들지 않았다.

## C-18: 인센티브 기초자료

새로 구체화한 계약: `from`과 `to`는 함께 지정하거나 모두 생략한다. 한쪽만 지정하거나 `from > to`면 400이다. 모두 생략하면 전체 투입 이력을 대상으로 한다.

- 기간 조건은 투입 기간과 조회 기간이 겹치는지 확인한다(양 끝 날짜 포함). 반환 날짜는 저장된 원래 투입 기간이다.
- 선택된 직원·프로젝트의 평가를 유형별로 집계한다. 평가일을 조회 기간으로 제한하지 않는다. 종료 후 등록한 평가를 투입 기간 필터 때문에 놓치지 않기 위한 선택이다.
- 직원별 `employeeId`, `employeeName`, `employmentStatus`, `totalCareerMonths`, `totalCareerText`, `assignments`, `evaluationAverages`를 반환한다.
- `assignments`: `assignmentId`, `projectId`, `projectName`, `role`, `assignStartDate`, `assignEndDate`.
- `evaluationAverages`: `projectId`, `evaluationType`, `evaluationCount`, `workScoreAverage`, `commScoreAverage`. 평가가 없거나 본인이 받은 평가이면 빈 배열이다.
- 총경력은 A의 MyBatis 공통 계산을 재사용한다. 조회 기간 끝이 아닌 `careerAsOfDate`(서버 오늘) 기준이다. 퇴직자는 퇴직일이 없어 총경력이 null이다.
- 공통 SQL의 날짜 파라미터에 `CAST(... AS DATE)`를 명시하여 날짜 덧셈으로 처리되게 했다. 계산 공식은 바꾸지 않았다.
- 평가를 투입·경력과 직접 다중 조인하지 않는다. `EXISTS`로 대상만 고른 뒤 평가 원본을 집계하여 여러 직무·재투입·경력에 따른 중복을 막는다.
- 인센티브 지급액, 가중치, 등급별 보너스는 계산하지 않는다.

## 다음 팀 통합 작업

1. D: C-10 직원번호/직무 배열, C-11 담당자를 선택 UI에 연결한 뒤 C-12를 호출한다. 인센티브 화면은 C-18의 기간 의미와 구조를 사용한다. 기존 고객사 선택·내 이력·내가 작성한 평가 화면은 이미 실제 API 연결 코드가 있다.
2. 화면에서 경영진 로그인 → 고객사·담당자 등록 → B 프로젝트 등록·인력 배정 → PM·고객·동료 평가 → 결과·이력·기초자료 조회까지 Oracle에서 확인했다(2026-11-14). H2 세션 전환을 실제 로그인 검증으로 기록하지 않는다.
3. Oracle에서 동시 등록(4건 동시 → 1건 저장), 평가와 일자 변경·퇴직 처리 경합, 중복(UK) 409, 한글 저장, 총경력 날짜 경계를 확인했다. 대량 데이터에서 C 쿼리 실행계획을 측정했고(`database/c/05_explain_c_queries.sql`), 인덱스 추가는 필요하지 않았다. 보류된 covering index를 임의로 채택하지 않았다.
4. 정상·실패 응답을 Oracle에서 API로 확인했고 PR #9 병합에 맞춰 노션 상태를 완료로 바꿨다. 자동 테스트만으로 완료 처리하지 않는다는 원칙은 유지한다.

## 원본 문서에 남은 합의 확인

로그인 ID(이메일), 직원번호(사전 발급 번호 입력), 기술 분류(`기타` 포함 5종), C-10 직원번호 포함·퇴직자 제외는 요구사항정의서 v0.5에 반영했다. 변경 내용은 `요구사항정의서_v0.5_변경사항.md`를 참고한다.

- 이전 ERD 설명의 종료일 NULL, 기간별 PM 1명, 과거 채번 구분은 현재 필수 종료일·프로젝트 전체 PM 1명·프로젝트 채번 정책과 맞춰 문서 담당자가 확정해야 한다.

C-18 기간 파라미터는 미정이던 명세를 이번 구현에서 구체화했다. 화면 연결 시 위 계약을 공유한다.
