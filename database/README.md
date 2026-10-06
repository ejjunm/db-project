# MJU Database Project - DB 실행 가이드

## 1. 개요

본 폴더는 **㈜프람트솔루션 프로젝트 인력·평가 관리 시스템**의 Oracle 데이터베이스 생성 및 초기 데이터 적재를 위한 SQL 스크립트로 구성되어 있습니다.

DBMS는 **Oracle 12c 이상**을 기준으로 하며, SQL Developer에서 실행할 수 있습니다.

---

## 2. 파일 구성

```text
db/
├── 00_reset.sql
├── 01_create_tables.sql
├── 02_insert_data.sql
├── 03_verify.sql
└── README.md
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
- `IdCounter`를 이용한 사번 및 프로젝트번호 채번 구조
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

현재 아래 컬럼은 SQL 실행 테스트를 위해 임시 문자열을 사용합니다.

```text
Employee.Password
Employee.RRN_Encrypted
Employee.RRN_Hash
```

예:

```text
TEST_BCRYPT_20240001
TEST_AES_20240001
TEST_HMAC_20240001
```

실제 Backend 연동 전에는 담당자가 생성한 **bcrypt / AES / HMAC 값으로 교체해야 합니다.**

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

Constraint 테스트는 `SAVEPOINT`와 `ROLLBACK`을 사용하므로 정상 데이터에는 영향을 주지 않습니다.

---

## 3. 최초 실행 방법

SQL Developer에서 프로젝트 DB 계정에 연결한 뒤 아래 순서로 실행합니다.

```text
1. 01_create_tables.sql
2. 02_insert_data.sql
3. 03_verify.sql
```

SQL Developer의 **Run Script (F5)** 방식으로 실행하는 것을 권장합니다.

---

## 4. 데이터베이스 초기화 후 재실행

개발 중 DB를 처음부터 다시 만들고 싶을 경우 아래 순서로 실행합니다.

```text
1. 00_reset.sql
2. 01_create_tables.sql
3. 02_insert_data.sql
4. 03_verify.sql
```

`00_reset.sql` 실행 후 아래 결과가 나오면 정상입니다.

```text
RemainingProjectTables = 0
```

---

## 5. 정상 실행 확인

`02_insert_data.sql` 실행 후 주요 데이터 건수는 다음과 같습니다.

```text
Employee    : 8
Project     : 5
Assignment  : 12
Evaluation  : 4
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
H-1 PASSED
H-2 PASSED
H-3 PASSED
H-4 PASSED
H-5 PASSED
```

---

## 6. 프로젝트 상태 판단 기준

`Project` 테이블에는 별도의 Status 컬럼을 저장하지 않습니다.

상태는 `StartDate`, `EndDate`, `SuspendDate`를 이용하여 계산합니다.

```text
오늘 < StartDate
→ 예정

StartDate <= 오늘 <= NVL(SuspendDate, EndDate)
→ 수행중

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
- Backend 인증 연동 전 테스트용 Password/RRN 값을 실제 암호화 값으로 교체해야 합니다.

---
