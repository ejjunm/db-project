# C 기능을 Swagger에서 직접 시험하기

## 실행

VS Code에서 DBproj 폴더를 열고 터미널에서 실행한다.

```powershell
mvn spring-boot:test-run "-Dspring-boot.run.main-class=com.prampt.demo.CDemoApplication"
```

접속: http://localhost:8081/swagger-ui.html

화면 제목은 **C 기능 체험 — 임시 데이터**다. 일반 실행의 8080 포트와 구분한다. 서버 종료는 실행한 터미널에서 Ctrl+C.

Oracle 설치나 DB 접속정보 없이 테스트 전용 H2 메모리 DB와 샘플 데이터로 실행된다. 새로고침해도 서버 실행 중에는 변경 내용이 유지되며, 서버를 종료하고 다시 실행하면 초기 데이터로 돌아간다. 실제 Oracle에서 동작을 검증하는 과정은 별도로 남아 있다.

## Swagger 사용법

1. 항목을 펼친다.
2. **Try it out**을 누른다.
3. 필요한 경로 변수·검색 조건·Request body를 입력한다.
4. **Execute**를 누른다.
5. **Server response**의 Code와 Response body를 확인한다.

선택 검색 조건을 사용하지 않을 때는 값을 입력하지 않는다. `string` 같은 예시 문구를 그대로 보내지 않는다. 예상한 400·401·403·409가 나오면 해당 오류 처리가 성공한 것이다. `Undocumented` 표시는 실제 응답 상태와 본문으로 판정한다.

## 1. 테스트 계정 선택

맨 위 **00 테스트 세션**에서 `POST /demo/session/{role}`을 펼친다. A의 로그인 필수 경로인 `/api/**` 밖에 둔 테스트 전용 경로이며 운영 코드의 로그인 검사를 완화하지 않는다.

- `role=MANAGER`: 경영진, 직원번호 `20240001`
- `role=EMPLOYEE`: 일반직원, 직원번호 `20240002`

먼저 `MANAGER`로 Execute. `200`, `loggedIn: true`, `authLevel: 경영진`을 확인한다. 같은 브라우저의 이후 요청에 세션 쿠키가 자동으로 사용된다.

이 기능은 직접 체험을 위한 테스트 계정 전환이며 A 담당의 실제 로그인 구현은 아니다. `src/test`에만 있고 일반 실행·배포 JAR에는 포함되지 않는다. 업무 API 자체의 세션·권한 검사는 그대로 거친다.

## 2. 고객사 등록·조회·수정

| 순서 | 항목 | 입력 | 기대 결과 |
| --- | --- | --- | --- |
| 1 | GET `/api/customers` | 없음 | 200, 초기 고객사 2개 |
| 2 | POST `/api/customers` | 아래 JSON | 201, 생성된 customerId |
| 3 | GET `/api/customers` | 없음 | 방금 등록한 고객사 포함 |
| 4 | PUT `/api/customers/{customerId}` | 2번에서 받은 ID, 이름 변경 | 204, 본문 없음 |
| 5 | GET `/api/customers` | 없음 | 수정한 이름 확인 |

등록 본문:

```json
{"customerName":"테스트 고객사"}
```

수정 본문:

```json
{"customerName":"수정한 고객사"}
```

오류 확인:

- `{"customerName":"한빛금융"}` 등록 → 409, `DAR-022` (초기 데이터와 중복)
- `{"customerName":""}` 등록 → 400, `INVALID_INPUT`
- `{"customerName":"고객사","customerId":99}` 등록 → 400 (허용하지 않은 입력 항목)
- 없는 ID `9999999999` 수정 → 404

## 3. 고객사 담당자

1. GET `/api/customers/{customerId}/contacts`에 `customerId=1` → 초기 담당자 조회.
2. POST 같은 경로에 아래 본문 → 201, `contactId` 반환.
3. PUT `/api/contacts/{contactId}`에 반환된 ID와 변경할 이름·연락처 입력 → 204.
4. 담당자 목록을 다시 조회해 변경 내용 확인.

```json
{"contactName":"테스트 담당자","contactInfo":"010-1234-5678"}
```

이름 누락·공백 → 400. 없는 고객사에 담당자 등록 → 404. 수정 본문에 `customerId`를 넣어 소속 변경 시도 → 400.

## 4. 기술 목록

- GET `/api/skills`: category 생략 → 초기 기술 5개.
- category=`언어` → Java 1개.
- category=`기타` → 업무분석 1개(최신 코드 정의서 반영).
- category=`잘못된값` → 400.

기술 등록·수정은 API가 아닌 SQL 시연 범위이므로 이 화면에는 등록·수정 항목이 없다.

## 5. 참여 이력

경영진 계정으로 확인한다.

| 항목 | 입력 | 초기 데이터 기준 기대 결과 |
| --- | --- | --- |
| GET `/api/history/me` | 없음 | 관리자 본인의 PM 투입 이력 2개 |
| GET `/api/history/employees/{employeeId}` | `20240002` | 이력 4개, 기간별 직무 확인 |
| 같은 항목 | `20240003` | 퇴직자 이력 1개도 조회 |
| 같은 항목 | `20240004` | 이력이 없는 직원이므로 빈 배열 |
| GET `/api/history/assignments` | date=`2026-06-30` | 종료일 당일을 포함해 5개 |
| 같은 항목 | date=`2026-07-01` | 다음 프로젝트 투입 1개 |

없는 직원 `99999999` → 404. 잘못된 날짜 `2026-02-30` → 400.

시점 조회는 과거 또는 오늘(서버 날짜 기준)만 허용한다. 오늘 날짜 → 200(투입이 없으면 빈 배열), 내일 날짜 → 400 `INVALID_INPUT`.

## 6. 평가 조회

경영진 계정으로 확인한다.

- GET `/api/evaluations/me` → 본인이 작성한 PM평가와 대리 입력한 고객평가, 초기 데이터 기준 총 2개. 본인이 피평가자인 평가는 대리 입력했어도 제외하며, 경영진도 동일하다. 이 예외 상황은 추가 자동 테스트에서 별도 데이터를 넣어 검증한다.
- GET `/api/evaluations`, projectId=`P2026001`, 나머지 생략 → 상세 3개와 유형별 평균.
- 같은 항목에 type=`동료` 추가 → 업무 평균 5, 의사소통 평균 3.
- 같은 항목에 employeeId=`20240001`만 지정 → averages와 evaluations가 모두 빈 배열. 경영진 본인이 받은 평가는 제외된다.
- 검색 조건을 모두 생략 → 400. employeeId 또는 projectId 중 하나가 필요하다.

위 결과는 초기 데이터 기준이다. 새 평가 등록 후에는 본인이 작성한 평가 목록이 늘어날 수 있다. 등록 체험에는 아래 `P2026003`을 사용한다.

## 7. 일반직원 권한과 로그아웃

1. **00 테스트 세션**의 POST에서 `role=EMPLOYEE`로 전환한다.
2. GET `/api/history/me` → 직원 `20240002`의 이력 4개.
3. GET `/api/evaluations/me` → 본인이 작성한 동료평가 1개.
4. GET `/api/skills` → 200.
5. GET `/api/customers`, GET `/api/evaluations?projectId=P2026001` → 403 `ACCESS_DENIED`.
6. DELETE `/demo/session` → 204, 로그아웃.
7. GET `/api/skills` → 401 `AUTH_REQUIRED`.

다시 MANAGER를 선택하면 경영진 테스트를 이어갈 수 있다.

## 8. 기존 공통 응답

`/api/common-check` 항목도 사용할 수 있다. 이 예제 API는 DB 저장 없이 공통 응답 형식만 확인한다.

- GET `/api/common-check/ok` → 200, `{"ok":true}`
- POST `/api/common-check/items`, `{"name":"테스트"}` → 201, `{"id":1}`
- DELETE `/api/common-check/items/1` → 204
- POST 위 items에 `{"name":""}` → 400
- GET `/api/common-check/error/409` → 409, `CONFLICT`
- GET `/api/common-check/error/500` → 500, `INTERNAL_ERROR`; 내부 오류 내용은 응답에 표시되지 않음

## 9. 새 평가 등록과 선택 목록 (C-10·11·12)

초기화 직후 평가가 없는 완료 프로젝트 `P2026003`을 사용한다. 서버 오늘이 종료일인 2026-06-30보다 뒤여야 한다.

1. MANAGER 선택 → GET `/api/projects/P2026003/members`: 직원 2명과 직무 배열 확인.
2. GET `/api/projects/P2026003/customer-contacts`: 담당자 `contactId=1` 확인.
3. POST `/api/projects/P2026003/evaluations`에 다음 본문 → 201, `evaluationId` 확인.

```json
{"evaluationType":"PM","evaluateeEmployeeId":"20240002","workScore":4,"commScore":5}
```

4. 똑같이 다시 등록 → 409 `DAR-013`. 신규 평가 ID가 추가되지 않아야 한다.
5. MANAGER 상태에서 다음 고객평가 등록 → 201.

```json
{"evaluationType":"고객","evaluateeEmployeeId":"20240002","evaluatorContactId":1,"workScore":5,"commScore":4}
```

6. EMPLOYEE로 전환한 뒤 다음 동료평가 등록 → 201. 같은 계정으로 `/customer-contacts` 조회는 403.

```json
{"evaluationType":"동료","evaluateeEmployeeId":"20240001","workScore":4,"commScore":4}
```

7. 점수를 0, 6, 1.5로 변경 → 400. `evaluationDate`/`evaluatorEmployeeId`를 본문에 추가 → 400.
8. MANAGER가 동료평가 등록 → 403. EMPLOYEE가 PM평가 등록 → 403. 직원 평가에서 피평가자를 본인으로 지정 → 400.
9. MANAGER가 고객평가의 피평가자를 `20240001`로 등록 → 201. 그러나 C-13·14·18에서 본인이 받은 해당 평가와 평균은 보이지 않아야 한다.

## 10. 인센티브 기초자료 (C-18)

MANAGER 선택 → GET `/api/history/incentive`, from=`2026-01-01`, to=`2026-06-30`.

- 200, `careerAsOfDate`와 직원별 `assignments`, `totalCareerMonths`, `evaluationAverages`를 확인한다. 퇴직자는 총경력이 null이다.
- 직무가 여러 개인 직원도 각 평가의 `evaluationCount`가 투입 건수만큼 늘어나면 안 된다.
- 평가 평균은 선택된 투입의 프로젝트 기준이다. 평가일을 위 기간으로 제한하지 않으므로 7월 이후 등록한 평가도 포함할 수 있다.
- 조회자 본인의 `evaluationAverages`는 빈 배열이다. 다른 직원의 평가는 유형별로 확인한다.
- from/to 중 하나만 입력하거나 시작일이 종료일보다 늦으면 400. 둘 다 생략하면 전체 이력을 조회한다.
- EMPLOYEE 계정으로 조회하면 403이다.

## 자동 테스트

서버를 켜 둔 채 별도 터미널에서도 실행할 수 있다. 자동 테스트 DB는 체험용 서버와 별개다.

```powershell
mvn test
```

자동 테스트는 H2·MockMvc·단위 테스트다. 평가 3유형, 권한/본인 결과 차단, 정수 점수, 중복·동시 등록, B의 평가 후 날짜 변경 차단, 집계 중복, A 세션과 테스트 계정의 연결을 확인한다. H2에 없는 `MONTHS_BETWEEN`은 날짜 전용 테스트 대역을 사용한다. Oracle의 실제 잠금·제약조건·날짜 계산 검증은 별도로 필요하다.

2026-11-06 검증: `mvn test` **116개 통과, 실패/오류 0개**. 위 체험 실행 명령으로 서버를 기동한 후 실제 HTTP로 세션 전환, 참여자/담당자 조회, 평가 3유형 등록, 중복 409, 인센티브 조회, 권한 403, 로그아웃 및 인증 401까지 12개 요청을 확인했다. Swagger 화면을 직접 누른 검증이나 실제 Oracle 검증은 아니다.

## 실행 방식 구분

| 명령 | 용도 |
| --- | --- |
| `mvn spring-boot:test-run "-Dspring-boot.run.main-class=com.prampt.demo.CDemoApplication"` | 이번에 추가한 임시 DB·테스트 계정으로 직접 체험, 포트 8081 |
| `mvn spring-boot:run "-Dspring-boot.run.profiles=common,api-check"` | 기존 공통 예제 API만 확인, 기본 포트 8080 |
| `mvn spring-boot:run "-Dspring-boot.run.profiles=oracle,api-check"` | 실제 Oracle·A 로그인과 연결한 업무 테스트 |
