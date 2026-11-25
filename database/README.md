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
- 직원번호는 회원가입 시 직접 입력합니다.
- `IdCounter`는 프로젝트번호 채번에만 사용합니다.
- `CounterType`은 `프로젝트`이며 순번 범위는 0~999입니다.
- 로그인 ID는 소문자 이메일이며 최대 100자입니다.
- 학력은 DB와 Java 모두 `고졸 이하 / 전문학사 / 학사 / 석사 / 박사`를 사용합니다.
- `Skill.Category`는 필수이며 `언어 / 프레임워크 / DBMS / 도구 / 기타`를 사용합니다.
- `EvaluationDate`를 생략하면 `TRUNC(SYSDATE)`가 저장됩니다.
- 평가 유형은 DB/API에서 `고객 / PM / 동료`를 사용합니다.
- 평가 중복 방지는 `UQ_Evaluation_Source`와 기존 CHECK를 유지하며, 추가 UNIQUE 인덱스 두 개는 사용하지 않습니다.
- 평가 항목을 `Evaluation` 테이블의 컬럼으로 관리
- `EvaluationDetail` 테이블은 사용하지 않음

일부 복합 업무 규칙은 일반 CHECK 제약만으로 처리하기 어려우므로 Trigger 또는 Application에서 검증합니다.

---

### `02_insert_data.sql`

개발 및 API 테스트를 위한 초기/예시 데이터를 적재합니다.

포함된 주요 테스트 데이터:

- 재직 직원 / 퇴직 직원
- 일반직원 / 경영진
- 여러 JobGroup 및 TechGrade
- Skill 및 EmployeeSkill
- 고객사 및 고객사 담당자
- 외부 경력
- 과거 프로젝트
- 수행 중 프로젝트
- 완료 프로젝트
- 중단 프로젝트
- 예정 프로젝트
- Participation
- PM / PL / 분석가 / 프로그래머 / 테스터 Assignment
- 고객 / PM / 동료 Evaluation
- 연도별 IdCounter

### 보안 관련 테스트 데이터

시드에는 가상의 개인정보를 사용합니다.

직원 108명의 아래 값은 `SeedCryptoTool`로 생성했습니다.
`02_insert_data.sql`은 `seed/generate_seed.py`로 만듭니다 (가이드의 회사 규모: 재직 100명 = 개발 70 + 마케팅·경영관리·연구개발 30, 퇴직 8명, 동시 수행 프로젝트 10개 안팎).
다시 만들 때: `python database/seed/generate_seed.py csv` → SeedCryptoTool(`--in=.local/seed/seed-employees.csv --out=.local/seed/seed-employees-crypto.csv`) → `python database/seed/generate_seed.py sql`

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
실제 로그인 가능 여부는 인증 API 구현 및 연동 검증이 필요합니다.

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

Constraint 테스트는 `SAVEPOINT`와 `ROLLBACK`을 사용하여 테스트 변경을 되돌립니다.
예상 오류 코드와 제약조건 이름이 모두 일치해야 PASS로 처리합니다.
고객·PM·동료 평가의 중복은 `UQ_Evaluation_Source`로 검증하며, 실패한 테스트가 있으면 마지막에 오류를 발생시킵니다.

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
파일의 기본 기준일은 최종 시연일 `2026-12-10`입니다. 두 발표일의 상태 비교는 `03_verify.sql`의 D-4에서 확인합니다.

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
Skill           : 40
IdCounter       : 4
Customer        : 14
Career          : 96
EmployeeSkill   : 560
CustomerContact : 26
Project         : 45
Participation   : 315
Assignment      : 384
Evaluation      : 539
```

아래 쿼리로 직접 확인할 수 있습니다.

```sql
SELECT COUNT(*) FROM Employee;
SELECT COUNT(*) FROM Project;
SELECT COUNT(*) FROM Assignment;
SELECT COUNT(*) FROM Evaluation;
```

`03_verify.sql`의 Constraint 테스트가 정상적으로 동작하면 Script Output에 다음과 같은 메시지가 표시됩니다.

```text
H-1 PASS
H-2 PASS
H-3 PASS
H-4 PASS
H-5 PASS
H-6 PASS
H-7 PASS
H-8 PASS
```

### Oracle 실행 검증 결과 (2026-11-01)

SQL Developer에서 실행한 `03_verify.sql`의 제공된 Script Output을 기준으로 확인했습니다.

| 검증 항목 | 결과 |
| --- | --- |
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
- 중간발표(2026-11-05)와 최종발표(2026-12-10)의 프로젝트 상태는 동일합니다.
- 두 기준일 모두 수행 중 5건, 종료 4건, 중단 1건, 예정 2건입니다.
- Oracle의 `03_verify.sql` 실행 검증은 2026-11-01 제공 로그 기준으로 통과했으며, 상세 결과는 5절에 기록했습니다.

---
