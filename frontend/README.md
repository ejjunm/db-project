# DB Project — React frontend

React + Vite frontend integrated with the A/B/C business APIs from `main` (`441efac`, including PR #9). The `feature/dai-frontend-complete` work adds the remaining screens and actions for all 47 existing business HTTP operations (A: 19, B: 12, C: 16). This is API coverage, not a claim that live Oracle acceptance testing has passed. Authentication uses the backend HTTP session; there are no browser-stored permissions or fallback mock project data.

## Local setup

Prerequisites: Node.js supported by the installed Vite version, Java 21, Maven, and the team's prepared Oracle database.

1. In the repository root, configure `DB_URL`, `DB_USER`, and `DB_PASSWORD` for the team's database and start the backend:

   ```bash
   mvn spring-boot:run -Dspring-boot.run.profiles=oracle
   ```

   The default `common` profile does not expose the database-backed business APIs. This command does not initialize the database. Use the team's existing prepared schema; do not reset a shared database for UI testing.

   If credentials are instead configured in an ignored root `application-local.yml`, run from the repository root with both profiles:

   ```bash
   mvn spring-boot:run -Dspring-boot.run.profiles=oracle,local
   ```

   Keep database credentials in backend-local configuration. Do not put them in frontend files or `VITE_*` environment variables.

2. In `frontend`, install dependencies with `npm ci` if needed. Copy `.env.example` to `.env.local` and set `API_PROXY_TARGET` if the backend is not at `http://localhost:8080`.

3. Start the frontend:

   ```bash
   npm run dev
   ```

   Open http://localhost:3000. The port is fixed: an occupied port is reported instead of silently switching. Restart Vite after changing `.env.local`.

All requests go to `/api` on the frontend origin and are proxied to the backend. Session cookies are sent with every request. `API_PROXY_TARGET` is a development/preview setting, not a browser environment variable. For production, configure the hosting reverse proxy to forward `/api` to Spring and serve the SPA entry for client routes. `vite preview` is for checking a build, not production hosting.

## Connected screens

| Screen | API |
| --- | --- |
| Login, signup, email availability | POST `/api/auth/login`, POST `/api/auth/signup`, GET `/api/auth/login-id/check` |
| Restore session, logout | GET `/api/me`, POST `/api/auth/logout` |
| Profile, name/education edit, password change | GET/PATCH `/api/me`, PATCH `/api/me/password` |
| Prior careers: list / add / edit / delete | GET/POST `/api/me/careers`, PUT/DELETE `/api/me/careers/{careerId}` |
| Skills: catalog / add / remove owned skill | GET `/api/skills?category=`, POST `/api/me/skills`, DELETE `/api/me/skills/{skillId}`; owned skills in GET `/api/me` |
| Projects, filters (keyword matches project name or number), status counts | GET `/api/projects?status=&customerId=&keyword=` |
| Project creation / detail / edit / cancellation before start | POST `/api/projects`, GET/PUT/DELETE `/api/projects/{projectId}` |
| Project suspension / change suspension date / cancel suspension | POST/PATCH/DELETE `/api/projects/{projectId}/suspension` |
| Customer selector and customer administration | GET/POST `/api/customers`, PUT `/api/customers/{customerId}` |
| Customer contacts: list / add / edit | GET/POST `/api/customers/{customerId}/contacts`, PUT `/api/contacts/{contactId}` |
| Assignable employees | GET `/api/employees?jobGroup=개발&status=재직` |
| Full assignment history and current distinct headcount | GET `/api/projects/{projectId}/assignments?current=false` |
| Assignment creation / period edit / cancellation before start | POST `/api/projects/{projectId}/assignments`, PATCH/DELETE `/api/assignments/{assignmentId}` |
| Personal history / written or entered evaluations | GET `/api/history/me`, GET `/api/evaluations/me` |
| Employee search / full details / HR and two-level role management | GET `/api/employees`, GET `/api/employees/{employeeId}`, PATCH `/api/employees/{employeeId}/hr`, PATCH `/api/employees/{employeeId}/auth-level` |
| Manager password reset / retirement or restoration | POST `/api/employees/{employeeId}/password-reset`, PATCH `/api/employees/{employeeId}/status` |
| Evaluation creation: participants / customer contacts / submit | GET `/api/projects/{projectId}/members`, GET `/api/projects/{projectId}/customer-contacts`, POST `/api/projects/{projectId}/evaluations` |
| Manager evaluation results and averages, CSV of the listed evaluations, deleting a wrongly entered evaluation | GET `/api/evaluations?employeeId=&projectId=&type=`, DELETE `/api/evaluations/{evaluationId}` |
| Manager employee history / assignments on a date | GET `/api/history/employees/{employeeId}`, GET `/api/history/assignments?date=` |
| Incentive source report and its CSV download | GET `/api/history/incentive?from=&to=` |

Signup sends an email in `loginId`, an issued eight-digit `employeeId`, `employeeName`, `rrn`, `finalEducation`, `hireDate`, `jobGroup`, and `password`. Confirmation is validated locally and not sent. Education uses `고졸 이하`; assignment roles are `PM`, `PL`, `분석가`, `설계자`, `프로그래머`, `테스터`.

Project IDs and current headcounts come from the server. Status codes are translated into Korean labels. Assignment checks allow separate periods for the same employee/role, reject overlapping inclusive dates and another PM, and respect hire dates and the project's actual end date. Server checks remain authoritative, including concurrent changes and 409 responses.

Manager-only screens derive from the server's `authLevel`. The server independently checks each API. A protected 401 returns to login, while 403/409 show server errors. The server re-reads the role and employment status on every request, so a 403 also makes the app reload `/api/me`; if another manager lowered this user's role, manager menus disappear without logging out. A retired user's next request returns 401. Password recovery directs the employee to management; it does not pretend to send an email. Retirement preserves records instead of deleting an employee.

## Where to find the new functions

| Menu / page | Actions |
| --- | --- |
| 내 정보 (`/me`) | Career forms and owned-skill editor below the profile/password forms |
| 직원·권한 관리 (`/admin/permissions`) | Filter by name, job group, grade, employment status and skill; select an employee to see full details and edit HR data |
| 고객사·담당자 (`/customers`) | Create/select/rename a customer; manage their contacts |
| 프로젝트 상세 (`/projects/{projectId}`) | Edit project, manage suspension, open assignment/evaluation screens |
| 인력 배정 (`/projects/{projectId}/assignments`) | Add/cancel assignments and edit their dates; find the employee by typing a name or number (optionally narrowed by skill) |
| 평가 작성 (`/evaluations/new`) | Pick one of my projects (not-yet-open ones are shown disabled with their opening date); choose target and scores |
| 평가 결과 (`/evaluations/results`) | Manager searches an employee and/or project by typing; once an employee is picked only that employee's projects are offered; sees averages and individual entries; deletes a wrongly entered evaluation |
| 직원 투입 이력 (`/admin/history`) | Manager searches an employee by name or number (including retired employees; picking one loads the history) or a past/today date |
| 인센티브 기초자료 (`/admin/incentive`) | Manager picks the payout period (or a shortcut: this year, half-years, last year, all), then searches/sorts a one-row-per-employee summary (projects, evaluation count, count-weighted averages) and expands a row for assignments and project/type averages; CSV exports everyone |

Evaluation registration is available to ordinary employees too. Membership and PM status come from the project's `/members` response, not the global management role. Employees pick from their own projects in `/history/me` (only participants can evaluate, so a project number from elsewhere is not accepted); this flow does not call the manager-only project list/detail or employee list. Only a project PM can request customer contacts and enter customer evaluations. Employee self-evaluation is blocked; PM entry of a customer's evaluation of the PM is allowed, but the received result remains hidden. Evaluation identity/date are set by the server, never submitted by the form. The backend remains authoritative for project completion, active employment and duplicates.

Suspending a project deletes future assignments and shortens overlapping assignments. The confirmation explains that changing/cancelling suspension does not automatically restore them. Once evaluations exist, project dates and suspension are locked; existing customer evaluations can also prevent changing the customer. For started assignments, only the end date is editable.

HR forms submit changed fields only. A masked resident number is never resent as a replacement. The resident number input appears only after ticking "주민등록번호 정정", because it is meant only for correcting a number mistyped at signup (SFR-002-04). Career dates must precede the hire date and cannot overlap. Incentive date filters select overlapping assignments (inclusive), not evaluation dates; both dates are required together or both are omitted. Reports exclude the viewer's received evaluations, including averages.

## Verification

```bash
npm test
npm run lint
npm run build
```

Unit tests cover cookie-bearing requests, request field types, 204 responses, 401/403/409, network/invalid responses, query encoding, password rules, roles, assignment dates/overlaps/PM restrictions, career boundaries, changed-only HR fields, evaluation permissions/payloads, suspension limits and report periods. Run backend tests separately from the repository root with `mvn test`.

Verification on 2026-11-11: 24 frontend tests passed; ESLint and the production build passed. Thirteen isolated Chrome scenarios with intercepted API fixtures passed: career/skill edits, HR edits, customer/contact edits, project/suspension edits, assignment period edits, peer evaluation and duplicate handling, non-manager PM customer evaluation, evaluation results, history/incentive reports, manager-route denial, session expiry, mobile overflow checks and resetting unsubmitted filters. These browser fixtures are test-only and do not connect to Oracle.

Before team acceptance, verify against the prepared Oracle database:

1. Register an approved test employee, check duplicate email and invalid password, then log in.
2. Reload a protected page; verify the server session is restored. Log out and verify protected routes return to login.
3. As management, create a future project for a real customer and verify it remains after reload.
4. Assign an active developer. Verify non-overlapping repeat assignments work, while overlap, second PM, dates before hire or after actual end are rejected.
5. Verify the server's current headcount counts a person once across roles and omits future/past assignments.
6. Cancel a future assignment/project and confirm persistence. Verify started records cannot be cancelled.
7. As an employee, verify direct manager URLs are denied and personal history/evaluations belong to that session.
8. Verify profile/password changes and manager role/status actions with dedicated test accounts.
9. Verify server-offline, session-expired, empty-result and conflict states. Check desktop and mobile layouts.
10. Add/edit a prior career and add/remove an owned skill; verify profile/career totals refresh. Reject overlapping careers and careers reaching the hire date.
11. As management, filter/select an employee and change HR data. Confirm unrelated fields and the masked resident number are not sent.
12. Create/rename a test customer, then add/edit a contact; use that customer in a project.
13. Edit a project and assignment dates. Test project suspension/date change/cancellation on disposable test data, checking assignment trimming/deletion and the lack of automatic restoration.
14. After a test project's actual end date, register peer and PM evaluations; as a project PM, enter a customer evaluation. Verify self/duplicate/retired-target restrictions and customer-contact scope. Verify a non-manager PM can use the flow.
15. As management, check evaluation result filters/averages, another employee's history, a past-date assignment query and incentive reports. Confirm own received evaluations are absent from both details and averages.

## Scope and verification limits

The existing A/B/C business HTTP operations now have frontend calls and reachable screens. Functions for which the backend has no API are deliberately absent: customer/contact deletion, evaluation editing/deletion, skill-catalog creation/editing (C-02/C-03 are SQL demonstrations), custom per-person permission checkboxes, password-reset email delivery and incentive payment calculations. Two global roles remain `일반직원` and `경영진`.

The implementation was checked against controller/DTO/service contracts. Automated frontend tests, lint/build and isolated browser checks with intercepted API fixtures do not replace the live Oracle acceptance steps above. No production fallback fixtures are included in the app. See `../docs/C_개발현황과_연동.md` for the C request/response contract and access rules.

The C-only Swagger demo at port 8081 uses a limited temporary schema and is not a substitute for an A/B/C integration test against Oracle.
