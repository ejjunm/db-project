# db-project

## 개발 환경 버전

| 항목 | 기준 버전 |
| --- | --- |
| Java JDK | 21 (기존 검증 환경: 21.0.12.1) |
| Maven | 3.9.16 |
| Oracle DB | Oracle AI Database Free 26ai, 23.26.3 |
| Spring Boot | 3.5.16 |
| MyBatis | 3.5.19 |
| MyBatis Spring Boot Starter | 3.0.5 |
| Oracle JDBC (ojdbc11) | 23.7.0.25.01 |
| Swagger (springdoc-openapi) | 2.8.17 |

Oracle DB는 기존에 준비한 설치 파일 기준입니다. 2026-11-14에 이 버전의 Oracle에서 팀 SQL 스크립트(00~03)로 DB를 만들고 C 담당 API를 실제로 호출해 확인했습니다(`main` 0ff82ca 기준). API 40개 검사, 동시성, 총경력 경계, 실행계획, 화면 통합 시나리오 결과는 [C Oracle 검증 결과](docs/C_Oracle_검증결과.md)에 정리했습니다.
시연 데이터는 2026-11-25에 프로젝트 가이드의 회사 규모(직원 100명, 월 평균 10개 프로젝트)에 맞게 다시 만들었고, 생성 방법과 검증 결과는 [DB 실행 가이드](database/README.md)에 있습니다.
DB 서버 버전과 JDBC 드라이버 버전은 서로 다른 항목입니다.

## C 담당 기능

기술 목록, 고객사·담당자 관리, 참여자·발주처 담당자 조회, 고객·PM·동료 평가 등록/조회, 참여 이력, 인센티브 기초자료 조회를 구현했습니다(HTTP API 17개, 기술 등록·수정은 SQL 시연).
구현 항목·팀원 연동·실행 방법은 [C 개발 현황과 연동 방법](docs/C_개발현황과_연동.md)을 참고하세요.

```bash
mvn test
```

Oracle 없이도 자동 테스트를 실행할 수 있습니다. 일반 업무 실행에는 `oracle` 프로필과 실제 DB·서버 로그인 세션이 필요합니다.

### Oracle 없이 Swagger에서 직접 체험

```powershell
mvn spring-boot:test-run "-Dspring-boot.run.main-class=com.prampt.demo.CDemoApplication"
```

`http://localhost:8081/swagger-ui.html`에서 **00 테스트 세션**의 MANAGER 또는 EMPLOYEE를 선택합니다.
테스트 소스에만 있는 실행 모드로, 임시 메모리 DB를 사용하고 재시작하면 데이터가 초기화됩니다.
단계별 입력값과 예상 결과는 [Swagger 직접 테스트 안내](docs/C_Swagger_직접테스트.md)를 참고하세요.
