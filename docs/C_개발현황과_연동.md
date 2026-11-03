# C 개발 현황과 연동 방법

## 확인한 팀원 코드 (2026-10-16)

- `origin/feature/dai-db-script` — `a2b8ba6`: Oracle 테이블·키·제약조건·초기 데이터.
- `origin/feature/dai-frontend` — `add7b7a`: React 데모 화면·브라우저 테스트 인증·메뉴 권한.
- `origin/main` — `eb83043`: 최초 프로젝트 구조.
- 확인 시점 원격에는 A 계정·직원, B 프로젝트·투입 백엔드 브랜치가 없었다.

위 브랜치의 파일을 수정하거나 병합하지 않고, 해당 DDL과 화면 연동 지점을 기준으로 C 소유 코드를 추가했다.

## 구현 범위

현재 업무 API는 12개다. 기존 공통 응답·오류 처리와 `/api/common-check`는 유지했다.

| 항목 | 메서드·경로 | 접근 권한 | 성공 결과 |
| --- | --- | --- | --- |
| C-01 | GET `/api/skills?category=` | 로그인 | 200 기술 배열 |
| C-04 | GET `/api/customers` | 경영진 | 200 고객사 배열 |
| C-05 | POST `/api/customers` | 경영진 | 201 `{customerId}` |
| C-06 | PUT `/api/customers/{customerId}` | 경영진 | 204 |
| C-07 | GET `/api/customers/{customerId}/contacts` | 경영진 | 200 담당자 배열 |
| C-08 | POST `/api/customers/{customerId}/contacts` | 경영진 | 201 `{contactId}` |
| C-09 | PUT `/api/contacts/{contactId}` | 경영진 | 204 |
| C-13 | GET `/api/evaluations/me` | 로그인 | 200 본인이 평가자·입력자인 평가 배열. 본인이 피평가자인 평가는 제외 |
| C-14 | GET `/api/evaluations?employeeId=&projectId=&type=` | 경영진 | 200 `{averages, evaluations}` |
| C-15 | GET `/api/history/me` | 로그인 | 200 본인 투입 이력 배열 |
| C-16 | GET `/api/history/employees/{employeeId}` | 경영진 | 200 직원 투입 이력 배열 |
| C-17 | GET `/api/history/assignments?date=YYYY-MM-DD` | 경영진 | 200 지정일 투입 배열. 과거·오늘만 허용, 미래는 400 |

선택 조건을 사용하지 않을 때는 해당 파라미터를 생략한다. `category=`처럼 빈 값을 보내지 않는다.
C-02·03 기술 등록·수정은 분담표의 SQL 시연 범위다. `database/c/04_skill_demo.sql`에 등록·수정·중복·분류 검증 예제를 추가했다. 실제 Oracle에서의 실행 확인은 남아 있다.

### 입력 및 조회 규칙

- 고객사 요청: `{"customerName":"새 고객사"}`. 앞뒤 공백 제거, 필수, 최대 100자. 중복은 409 `DAR-022`.
- 담당자 요청: `{"contactName":"담당자","contactInfo":"연락처"}`. 이름은 필수·최대 50자, 연락처는 선택·최대 100자.
- C-09는 합의된 이름·연락처만 변경한다. `customerId`를 본문에 보내면 400. 소속 변경 기능은 미정 사항 #8 결정 후 별도로 추가한다.
- 없는 고객사·담당자·직원·프로젝트는 해당 대상 조회/수정에서 404. 존재하는 대상의 조회 결과가 없으면 빈 배열.
- 숫자 ID는 1~9999999999. 직원번호는 숫자 8자리, 프로젝트번호는 `P`와 숫자 7자리.
- 기술 분류는 팀 DDL의 `언어`, `프레임워크`, `DBMS`, `도구`를 따른다. 분류가 NULL인 기술도 전체 목록에는 포함한다.
- 이력은 투입 기간별 행을 유지하고 시작일·종료일 순으로 반환한다. 직원별·시점별 조회에는 퇴직자 이력도 포함한다. 지정 날짜의 시작·종료 당일을 모두 포함한다. C-17의 지정일은 과거 또는 오늘(서버 날짜 기준)이어야 하며 미래 날짜는 400 `INVALID_INPUT`이다(SFR-005-01).
- C-13은 본인이 작성·입력한 평가 중 본인이 피평가자인 평가는 제외한다. PM이 본인에 대한 고객평가를 대리 입력한 경우에도 적용하며, 경영진에게도 동일하다(SER-007).
- C-14는 직원번호 또는 프로젝트번호가 필요하다. 둘 다 있으면 교집합. 유형은 `고객`, `PM`, `동료` 중 선택.
- 평가 결과 목록과 평균 모두 조회자 본인이 받은 평가를 제외한다. `Assignment`와 조인하지 않아 직무가 여러 개인 직원의 평가가 중복 집계되지 않는다.
- 평균은 평가 유형별 `evaluationCount`, `workScoreAverage`, `commScoreAverage`로 반환하며 소수 둘째 자리까지 반올림한다. 결과가 없으면 평균·상세 모두 빈 배열이다.

## A 담당과 연결

기존 합의대로 실제 서버 `HttpSession`에 다음 두 값을 저장하면 C API가 사용한다.

```java
session.setAttribute("employeeId", "20240001");
session.setAttribute("authLevel", "경영진"); // 또는 일반직원
```

`CAccess`가 붙은 C 컨트롤러만 별도 인터셉터에서 검증한다. A의 로그인/인터셉터 클래스는 새로 구현하지 않았다. 세션이 없으면 401, 일반직원이 경영진 API를 요청하면 403이다. 요청 헤더·본문의 직원번호나 권한으로 서버 세션을 만들지 않는다.

현재 D의 브라우저 `sessionStorage` 데모 로그인에는 서버 세션이 없으므로 C API 인증에 사용할 수 없다. 운영 코드에 테스트 로그인이나 인증 우회 기능은 넣지 않았다. 자동 테스트만 `MockHttpSession`으로 각 권한을 검증한다.

## B 담당에게 제공

```java
// com.prampt.evaluation.service.EvaluationService
boolean existsByProject(String projectId)
```

프로젝트에 평가가 하나라도 있으면 true다. 프로젝트 수정·중단 처리의 규칙 확인에서 호출할 수 있다. 외부 HTTP API는 아니다. 검사와 실제 프로젝트 변경 사이의 동시성 제어는 B의 트랜잭션과 추후 평가 등록 기능에서 맞춰야 한다.

## D 프론트엔드와 연결

현재 데모 데이터와 실제 DB의 필드/값은 다음 차이가 있다.

| 데모 | C API/DB | 화면 연결 시 작업 |
| --- | --- | --- |
| 고객사 `{id:'C001', name:'...'}` | `{customerId:1, customerName:'...'}` | 선택 옵션의 값·표시 이름을 실제 필드로 변경 |
| 직원 `E20260001` | `20260001` | 숫자 8자리 문자열 사용 |
| 브라우저 사용자 name/email/authLevel | 서버 세션 employeeId/authLevel | A 로그인 API와 쿠키 세션 연결 |
| `/me/history` 빈 화면 | GET `/api/history/me` | 반환되는 이력 배열 표시 |
| `/evaluations/me` 빈 화면 | GET `/api/evaluations/me` | PM·동료 작성 평가 및 고객평가 대리 입력 목록 표시 |

이력 행 예시:

```json
{"assignmentId":1,"employeeId":"20240002","employeeName":"개발자","projectId":"P2026001","projectName":"프로젝트","role":"프로그래머","assignStartDate":"2026-01-01","assignEndDate":"2026-06-30"}
```

프론트의 임의 메뉴 권한은 현재 DB 스키마에 저장되지 않는다. C API의 서버 권한은 분담표의 로그인/경영진 규칙이다. 실제 메뉴 권한 저장은 별도 팀 합의가 필요하다. 개발 시 프록시 또는 허용 origin·쿠키 정책은 A/D와 맞춘다.

## 지금 실행 가능한 자동 테스트

프로젝트 루트에서:

```powershell
mvn test
```

기존 공통 테스트와 C 업무 통합 테스트가 실행된다. H2는 `test` 범위 의존성으로만 포함되며, 테스트가 지정한 메모리 DB를 매 테스트마다 새로 만든다. 사용자 Oracle 설정과 실제 데이터를 사용하지 않는다. 컨트롤러→서비스→MyBatis XML→H2 쿼리까지 실행하고 권한/입력/ID 반환/이력/평가 집계를 검증한다.

H2의 Oracle 호환 모드가 실제 Oracle 검증을 대체하지는 않는다. 팀 Oracle에 접속할 수 있게 되면 IDENTITY 생성 키 반환, 날짜/문자열 처리, DB 고유 제약조건과 동시 등록을 추가 확인한다.

## Oracle 연결 후 실행

D 담당 SQL로 테이블과 시드 데이터가 준비된 DB를 사용한다. 공용 DB 초기화 스크립트는 임의로 실행하지 않는다.

```powershell
$env:DB_URL = "jdbc:oracle:thin:@//서버주소:1521/서비스명"
$env:DB_USER = "발급받은계정"
$env:DB_PASSWORD = "발급받은비밀번호"
mvn spring-boot:run "-Dspring-boot.run.profiles=oracle,api-check"
```

Swagger: `http://localhost:8080/swagger-ui.html`. `oracle`과 DB를 끄는 `common` 프로필을 함께 사용하지 않는다. 기본 `common,api-check` 실행은 기존 공통 API 확인용으로 그대로 동작한다. 업무 API는 `oracle`에서만 등록된다.

이 일반 실행 방식의 Swagger 업무 테스트는 A의 실제 로그인으로 같은 브라우저에 서버 세션 쿠키가 생성된 뒤 가능하다.

### Oracle 없이 직접 체험하기

별도로 추가한 테스트 전용 실행기는 `src/test` 안에만 있으며, 메모리 DB와 고정 테스트 계정을 사용한다. 실제 업무 코드의 권한 검사는 유지된다.

```powershell
mvn spring-boot:test-run "-Dspring-boot.run.main-class=com.prampt.demo.CDemoApplication"
```

접속은 `http://localhost:8081/swagger-ui.html`. 먼저 **00 테스트 세션**에서 MANAGER 또는 EMPLOYEE를 선택한다. 일반 앱 실행과 배포 JAR에는 이 계정 전환 기능이 포함되지 않는다. 자세한 입력값은 [Swagger 직접 테스트 안내](C_Swagger_직접테스트.md)에 정리했다.

## 남은 C 범위

- C-10·11: 참여자/발주처 담당자 조회. B의 참여 여부·PM 확인 서비스와 식별용 직원번호 반환 합의를 연결한다.
- C-12: 평가 등록. A 재직 여부와 B 참여자·PM·실제 종료일·발주처 서비스, 평가 중복/자기평가 규칙, 동시성 처리가 필요하다.
- C-18: 인센티브 기초자료. 조회 기간 합의 및 A 총 경력 SQL이 필요하다.
- Oracle 실제 접속 검증, A 로그인과 D 화면 연결, 팀 통합 테스트.
- 팀 문서에는 IdCounter 코드가 '직원'/'프로젝트'지만 D DDL은 'EMP'/'PRJ'다. C는 채번하지 않으며 A/B/D가 값을 맞춰야 한다.

아직 미정인 범위는 이번 구현에 임의로 추가하지 않았다. C 코드는 `feature/hwiseong` 작업 폴더에 있고 팀원 브랜치와 main은 변경하지 않았다.
