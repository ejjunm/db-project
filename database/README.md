# MJU Database Project - DB 실행 가이드

## 1. 개요

본 폴더는 **㈜프람트솔루션 프로젝트 인력·평가 관리 시스템**의 Oracle 데이터베이스 생성 및 초기 데이터 적재를 위한 SQL 스크립트로 구성되어 있습니다.

DBMS는 **Oracle 12c 이상**을 기준으로 하며, SQL Developer에서 실행할 수 있습니다.

---

## 2. 파일 구성

```text
database/
├── 00_reset.sql
├── 01_create_tables.sql
├── 02_insert_data.sql
├── 03_verify.sql
├── README.md
├── checks/
└── seed/
```

### `00_reset.sql`

개발 및 테스트 중 데이터베이스를 초기 상태로 되돌릴 때 사용합니다.

- 프로젝트 관련 11개 테이블 삭제
- FK 의존성을 고려하여 자식 테이블부터 삭제
- `CASCADE CONSTRAINTS PURGE` 사용
- 테이블이 존재하지 않는 경우에도 스크립트가 중단되지 않도록 처리
- 마지막에 프로젝트 테이블이 모두 삭제되었는지 확인

> 주의: 실행하면 현재 프로젝트 테이블과 데이터가 모두 삭제됩니다.

---

### `01_create_tables.sql`

프로젝트에 필요한 테이블, 제약조건 및 인덱스를 생성합니다.

생성되는 테이블은 총 11개입니다.

```text
Employee
Career
Skill
EmployeeSkill
IdCounter
Customer
CustomerContact
Project
Participation
Assignment
Evaluation
```

주요 내용:

- Primary Key
- Foreign Key
- NOT NULL
- UNIQUE
- DEFAULT
- CHECK
- 조회 및 FK 처리를 위한 Index

ERD v1.1 기준으로 다음 구조를 반영합니다.

- `Project.Status` 컬럼을 저장하지 않고 날짜를 기준으로 상태를 계산
- `Participation`과 `Assignment`를 분리
- 직원번호는 인사관리 담당자가 직원을 등록할 때 시스템이 발급합니다 (입사연도 + 연도별 순번 4자리). 직원은 받은 번호로 회원가입합니다.
- 회원가입 전 직원은 `LoginID`·`Password`가 NULL입니다 (`CK_Employee_Account`: 둘 다 NULL이거나 둘 다 값 있음).
- 권한은 `일반직원 / 인사관리 / 경영진`이며, 인사관리는 경영관리 직군만 가질 수 있습니다 (`CK_Employee_HrRole`).
- `IdCounter`는 프로젝트번호·직원번호 채번에 사용합니다. `CounterType`은 `프로젝트`(순번 0~999) / `직원`(0~9999)입니다.
- 로그인 ID는 소문자 이메일이며 최대 100자입니다.
- 학력은 DB와 Java 모두 `고졸 이하 / 전문학사 / 학사 / 석사 / 박사`를 사용합니다.
- `Skill.Category`는 필수이며 `언어 / 프레임워크 / DBMS / 도구 / 디자인·편집 / 마케팅 / 연구·분석 / 경영지원 / 기타`를 사용합니다.
- `Skill.Status`는 `승인 / 검토중`입니다. 직원이 요청한 기술은 검토중으로 본인 프로필에만 보이고, 인사가 승인·병합·반려합니다 (`RequestedBy`).
- 기술명은 대소문자·공백을 무시하고 중복을 막습니다 (함수 기반 UNIQUE 인덱스 `UQ_Skill_NormName`).
- `EvaluationDate`를 생략하면 `TRUNC(SYSDATE)`가 저장됩니다.
- 평가 유형은 DB/API에서 `고객 / PM / 동료`를 사용합니다.
- 평가 중복 방지는 `UQ_Evaluation_Source`와 기존 CHECK를 유지하며, 추가 UNIQUE 인덱스 두 개는 사용하지 않습니다.
- 평가 항목을 `Evaluation` 테이블의 컬럼으로 관리
- `EvaluationDetail` 테이블은 사용하지 않음

일부 복합 업무 규칙은 일반 CHECK 제약만으로 처리하기 어려우므로 Trigger 또는 Application에서 검증합니다.

---

### `02_insert_data.sql`

최종 시연용 데이터를 적재합니다. 멘토링 피드백("시연 데이터는 최대한 실제처럼")에 따라 프로젝트 가이드의 회사 규모를 그대로 가정해 `seed/generate_seed.py`로 만들고, `seed/generate_extra.py`로 2025년에 인력이 비던 시기의 소규모 프로젝트를 더했습니다.

| 가정 | 데이터 |
| --- | --- |
| 직원 100명 = 개발 70 + 마케팅·경영관리·연구개발 30 | 재직 100명 (개발 70, 경영관리 13, 마케팅 9, 연구개발 8) + 이력 보존용 퇴직자 8명. 경영진 권한 5명(임원), 인사관리 2명(한상우·문수연). 신입 정성우는 사번만 발급되고 아직 가입 전 |
| 개발자가 월 평균 10개 정도의 프로젝트 수행 | 프로젝트 52건 (구축·고도화·연간 운영유지보수·ISP). 2025-01 ~ 2027-01 월별 동시 수행 10~13건. 개발자 1명당 참여 프로젝트는 대부분 4~6건 |
| 남는 인력으로 소규모 프로젝트 수행 | 2025년 1~4월·8~11월에 비어 있던 인력으로 2~3개월짜리 고도화·ISP 7건(3~5명)을 수행. 그 기간에 다른 투입이 없는 사람만 배치하고, 맡을 PM이 없는 건은 수주하지 않은 것으로 봄 |
| PM은 한 번에 한 프로젝트 | 운영·유지보수·ISP PM과의 겸임만 허용 (AS-08). 대형 프로젝트 PM이 겹치던 3건은 그 시기에 비어 있던 사람에게 넘김. 예외: 박성진(P2025026·P2026005, 원래 시드에서 PM 고정) |
| 시연용 일반직원 송기훈 | 평가 대기 중인 P2026010(11/20 종료)의 PM이라 PM평가·고객평가 입력을 바로 시연할 수 있음. 그 기간과 겹치던 다른 투입은 앞뒤로 정리 |
| 2025-01-01 이후 종료된 프로젝트부터 시스템에 이관 | 2024년 착수분은 원래 번호를 유지해 번호가 비어 있음 (P2024014, P2024016 ...) |
| 직무별 투입 시점이 다름 | 분석가·설계자는 초반, 프로그래머는 중반, 테스터는 후반, PM·PL은 전 기간. 한 사람이 분석가 → 설계자 → 프로그래머로 직무를 바꾸는 경우와 PL이 초반 분석을 겸하는 경우 포함 |
| 종료된 프로젝트는 평가 실시 | 고객·PM·동료 평가 582건. 평가 대기 사례: P2026010(11/20 종료), P2026007(PM평가만) |
| 데이터 기준일 2026-11-25, 최종 시연일 2026-12-10 | 두 날짜 사이에 착수·종료·투입 경계가 없어 리허설과 시연 결과가 같음 |

이름은 중복 없이 만들고 동명이인 1쌍(김지훈, `kimjihoon2`)만 일부러 두었습니다. 고객사·담당자·이전 직장은 모두 가상의 이름이며 실제 기관과 무관합니다.

### 보안 관련 테스트 데이터

시드에는 가상의 개인정보를 사용합니다.

직원 108명의 아래 값은 `SeedCryptoTool`로 생성했습니다 (주민등록번호는 가상의 값).

다시 만들 때 (프로젝트 루트에서):

1. `python database/seed/generate_seed.py csv` → `.local/seed/seed-employees.csv`
2. SeedCryptoTool `--in=.local/seed/seed-employees.csv --out=.local/seed/seed-employees-crypto.csv`
3. `python database/seed/generate_extra.py` → `02_insert_data.sql` (generate_seed.py 데이터를 그대로 만든 뒤 소규모 프로젝트를 더하고, 2025년 착수 프로젝트 번호를 착수일 순으로 다시 매김. `generate_seed.py sql`만 실행하면 추가 프로젝트가 빠진 이전 버전이 나옴)

직원 명단을 바꾸지 않았다면 기존 암호화 CSV를 그대로 쓰므로 3번만 실행하면 됩니다. 난수 시드가 고정되어 있어 같은 입력이면 같은 SQL이 나옵니다. `python database/seed/generate_seed.py`만 실행하면 SQL을 쓰지 않고 월별 투입 현황만 출력합니다.

- `Password`: bcrypt 해시
- `RRN_Encrypted`: AES-GCM 암호문
- `RRN_Hash`: HMAC-SHA256 해시

백엔드는 시드 생성 시 사용한 것과 동일한 암호화 키를 사용해야 합니다.

시연용 로그인 정보:

- 경영진: `jeonjonghoon@prampt.co.kr`(사업본부장), `choijunho@prampt.co.kr`(경영지원실장)
- PM 시연: `parksoyeon@prampt.co.kr` (P2026010, 11/20 종료·평가 전) / 동료평가 시연: `hanjiwon@prampt.co.kr`
- 퇴직자 예: `kanghyunwoo@prampt.co.kr` (로그인 거부 확인용)
- 경영진 초기 비밀번호: `Manager123!`
- 그 외 직원 초기 비밀번호: `Employee123!`

퇴직자는 로그인 성공 시연 계정으로 사용하지 않습니다.
위 계정의 로그인과 퇴직자 거부(403)는 2026-11-25 백엔드 연동으로 확인했습니다.

입력 및 출력 CSV는 Git에서 제외되는 `.local/`에 보관합니다.

---

### `03_verify.sql`

DB 생성 및 데이터 적재 결과를 확인하기 위한 검증 스크립트입니다.

검증 내용:

- 11개 테이블 생성 여부
- Constraint 상태
- Index 생성 여부
- 테이블별 데이터 건수
- 직원/경력/기술 조회
- 고객사/담당자 조회
- 프로젝트 상태 계산
- 프로젝트 투입 현황
- 직원별 프로젝트 이력
- 프로젝트별 PM 조회
- 평가 데이터 및 평균 점수
- IdCounter 확인
- 주요 Constraint 위반 테스트
- 업무 규칙 데이터 점검 (J: CHECK로 막을 수 없는 7절 규칙을 시드가 지키는지 위반 건수로 확인)

Constraint 테스트는 `SAVEPOINT`와 `ROLLBACK`을 사용하여 테스트 변경을 되돌립니다.
예상 오류 코드와 제약조건 이름이 모두 일치해야 PASS로 처리합니다.
고객·PM·동료 평가의 중복은 `UQ_Evaluation_Source`로 검증하며, 실패한 테스트가 있으면 마지막에 오류를 발생시킵니다.

---

### `checks/B_project_assignment.sql`

B 담당 기능(프로젝트·투입, B-01~B-12)의 SQL과 다른 파트가 호출하는 규칙 확인 SQL을 시드 데이터로 실행해 봅니다. 항목마다 `기대:` 줄과 실제 결과를 비교합니다. 쓰기 확인은 SAVEPOINT 안에서 하고 되돌립니다.

### `seed/generate_seed.py`

`02_insert_data.sql`을 만드는 생성기입니다. 직원 명단, 프로젝트 목록, 직무별 투입 구간 같은 가정을 코드 안에 표로 두고, 그 가정에서 투입·평가를 만든 뒤 7절 업무 규칙을 점검합니다.

---

## 3. 최초 실행 방법

SQL Developer에서 프로젝트 DB 계정에 연결한 뒤 아래 순서로 실행합니다.

```text
1. 01_create_tables.sql
2. 02_insert_data.sql
3. 03_verify.sql
4. checks/B_project_assignment.sql
```

SQL Developer의 **Run Script (F5)** 방식으로 실행하는 것을 권장합니다.

빈 테스트 스키마에서 실행합니다. `checks/B_project_assignment.sql`은 B 담당 기능의 SQL 시나리오를 확인하며, 변경 사항은 각 시나리오의 SAVEPOINT로 되돌립니다.
파일의 기본 기준일은 최종 시연일 `2026-12-10`입니다. 데이터 기준일 `2026-11-25`와 시연일의 상태 비교는 `03_verify.sql`의 D-4에서 확인합니다.

예상하지 못한 SQL 오류는 `WHENEVER SQLERROR EXIT SQL.SQLCODE ROLLBACK`으로 실행을 중단합니다.
DDL은 이미 반영되었을 수 있으므로 오류 후 같은 스크립트를 무작정 재실행하지 않습니다.
첫 번째 오류를 해결한 뒤, 폐기 가능한 테스트 데이터에 한해서 초기화 후 다시 실행합니다.

---

## 4. 데이터베이스 초기화 후 재실행

개발 중 DB를 처음부터 다시 만들고 싶을 경우 아래 순서로 실행합니다.

```text
1. 00_reset.sql
2. 01_create_tables.sql
3. 02_insert_data.sql
4. 03_verify.sql
5. checks/B_project_assignment.sql
```

`00_reset.sql` 실행 후 아래 결과가 나오면 정상입니다.

```text
RemainingProjectTables = 0
```

---

## 5. 정상 실행 확인

`02_insert_data.sql` 실행 후 주요 데이터 건수는 다음과 같습니다.

```text
Employee        : 108
Skill           : 81 (승인 78 + 검토중 3)
IdCounter       : 20 (프로젝트 4 + 직원 16)
Customer        : 14
Career          : 96
EmployeeSkill   : 683
CustomerContact : 26
Project         : 52
Participation   : 338
Assignment      : 402
Evaluation      : 582
```

아래 쿼리로 직접 확인할 수 있습니다.

```sql
SELECT COUNT(*) FROM Employee;
SELECT COUNT(*) FROM Project;
SELECT COUNT(*) FROM Assignment;
SELECT COUNT(*) FROM Evaluation;
```

`03_verify.sql`이 정상적으로 끝나면 Script Output의 B(건수 11개), D-4(상태 8개), H(제약조건 8개), J(업무 규칙 15개) 결과가 모두 PASS입니다.

```text
H-1 PASS: UQ_Employee_LoginID
...
H-8 PASS: UQ_Evaluation_Source
J-01 경력 종료일 < 입사일 (DAR-003)        0 PASS
...
J-15 채번 마지막 번호 < 실제 최대 번호 (AS-17)  0 PASS
```

### Oracle 실행 검증 결과 (2026-11-25)

Oracle 23ai 컨테이너의 빈 계정에서 `00_reset → 01 → 02 → 03 → checks/B_project_assignment.sql`을 실행한 결과입니다.

| 검증 항목 | 결과 |
| --- | --- |
| A: 테이블 및 제약조건 | 테이블 11개, 제약조건 101개 모두 ENABLED |
| B: 초기 데이터 건수 | 11개 테이블 모두 예상 건수와 일치, 11/11 PASS |
| D-4: 기준일·시연일의 프로젝트 상태 | 2026-11-25 및 2026-12-10 모두 수행 중 12·종료 28·중단 2·예정 3, 8/8 PASS |
| F-3: 평가 유형 | P2026005 고객·PM·동료 모두 존재, P2026007 PM평가만, P2026010 평가 전 |
| G: 프로젝트 채번 | 2024년 21, 2025년 19, 2026년 18, 2027년 3 |
| H: 제약조건 테스트 | H-1~H-8 모두 PASS |
| J: 업무 규칙 데이터 점검 | 15개 규칙 위반 0건 |
| B 점검 스크립트 | 기대값 29개 항목 모두 일치 |
| 실행 오류 | ORA-, PLS-, SP2- 오류 및 FAIL 결과 없음 |
| 시연 계정 (백엔드 연동) | 경영진·PM·동료평가 계정 로그인 성공, 퇴직자 로그인 403, 주민등록번호 복호화·마스킹 정상 |

H-6~H-8에서 추가 UNIQUE 인덱스 없이 `UQ_Evaluation_Source`가 고객·PM·동료 평가의 중복을 차단하는 것을 확인했습니다.

이 결과는 해당 시드 데이터와 검증 스크립트 범위의 확인입니다. 새로 입력하는 데이터의 7절 업무 규칙은 애플리케이션이 검증합니다.

--- | --- |
| A: 테이블 및 제약조건 | 테이블 11개, 제약조건 101개 모두 ENABLED |
| B: 초기 데이터 건수 | 11개 테이블 모두 예상 건수와 일치, 11/11 PASS |
| D-4: 두 발표일의 프로젝트 상태 | 2026-11-05 및 2026-12-10, 8/8 PASS |
| F-3: 평가 유형 | P2026002와 P2026008 각각 고객·PM·동료 평가 존재 |
| G: 프로젝트 채번 | 2025년 1, 2026년 9, 2027년 2 |
| H: 제약조건 테스트 | H-1~H-8 모두 PASS |
| 실행 오류 | 제공된 로그에서 ORA-, PLS-, SP2- 오류 및 FAIL 결과 없음 |

H-6~H-8에서 추가 UNIQUE 인덱스 없이 `UQ_Evaluation_Source`가 고객·PM·동료 평가의 중복을 차단하는 것을 확인했습니다.

이 결과는 해당 시드 데이터와 검증 스크립트 범위의 Oracle 실행 확인입니다.
실제 로그인, 암호화 데이터의 API 처리, 프런트엔드 연동 및 아래 7절의 애플리케이션 업무 규칙은 별도 통합 테스트가 필요합니다.

---

## 6. 프로젝트 상태 판단 기준

`Project` 테이블에는 별도의 Status 컬럼을 저장하지 않습니다.

상태는 `StartDate`, `EndDate`, `SuspendDate`를 이용하여 계산합니다.

```text
오늘 < StartDate
→ 예정

StartDate <= 오늘 <= NVL(SuspendDate, EndDate)
→ 수행 중

실제 종료일 < 오늘 AND SuspendDate IS NOT NULL
→ 중단

실제 종료일 < 오늘 AND SuspendDate IS NULL
→ 종료
```

실제 종료일은 다음과 같이 계산합니다.

```sql
NVL(SuspendDate, EndDate)
```

---

## 7. Application / Trigger에서 추가 검증할 규칙

다음 규칙은 현재 `01_create_tables.sql`의 일반적인 CHECK 제약만으로 완전히 처리하지 않으며, Backend 또는 Trigger에서 추가 검증해야 합니다.

```text
1. Career.EndDate < Employee.HireDate
2. 같은 직원의 Career 기간 중복 금지
3. Assignment 기간은 프로젝트 실제 수행기간 안에 존재해야 함
4. Assignment 시작일은 직원 HireDate 이후여야 함
5. 동일 Employee + Project + Role 기간 중복 금지
6. 프로젝트당 PM은 최대 1명
7. 투입 대상은 JobGroup='개발' AND EmploymentStatus='재직'
8. 평가 대상자는 평가 가능한 재직 상태여야 함
9. 고객평가 담당자는 해당 프로젝트 고객사 소속이어야 함
10. PM평가/동료평가/고객평가 입력자 역할 검증
11. EvaluationDate는 프로젝트 실제 종료일 이후여야 함
12. 평가가 존재하는 프로젝트의 주요 일자 변경 제한
```

---

## 8. 개발 시 주의사항

- 테이블/컬럼 물리명은 PascalCase 규칙을 사용합니다.
- Oracle 문자열 타입은 `VARCHAR2(n CHAR)`를 사용합니다.
- 날짜는 `DATE` 타입을 사용합니다.
- PK 및 UNIQUE 제약은 Oracle이 자동으로 인덱스를 생성하므로 동일한 인덱스를 중복 생성하지 않습니다.
- 테스트 데이터 수정 시 FK 관계를 고려해야 합니다.
- `00_reset.sql`은 프로젝트 테이블과 데이터를 모두 삭제하므로 필요한 경우에만 실행합니다.
- 시드 암호화 값은 반영되어 있으며 실제 인증 API 연동은 별도로 검증합니다.
- 시드의 데이터 기준일은 2026-11-25, 최종 시연일은 2026-12-10입니다. 그 사이에는 착수·종료·투입 경계가 없어 두 날짜의 상태가 같습니다 (수행 중 12건, 종료 35건, 중단 2건, 예정 3건).
- 시드는 손으로 고치지 말고 `seed/generate_seed.py`를 고친 뒤 다시 만듭니다. 생성기가 7절 업무 규칙을 먼저 점검하고, 위반이 있으면 SQL을 만들지 않습니다.
- Oracle 실행 검증은 2026-11-25 기준으로 통과했으며, 상세 결과는 5절에 기록했습니다.

---
