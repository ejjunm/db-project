# DB Project — React frontend

React + Vite frontend integrated with the A/B/C APIs on `main` (`d036bdc`). Authentication uses the backend HTTP session; there are no demo accounts, browser-stored permissions, or fallback mock project data.

## Local setup

Prerequisites: Node.js supported by the installed Vite version, Java 21, Maven, and the team's prepared Oracle database.

1. In the repository root, configure `DB_URL`, `DB_USER`, and `DB_PASSWORD` for the team's database and start the backend:

   ```bash
   mvn spring-boot:run -Dspring-boot.run.profiles=oracle
   ```

   The default `common` profile does not expose the database-backed business APIs. This command does not initialize the database. Use the team's existing prepared schema; do not reset a shared database for UI testing.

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
| Prior careers and current skills (read only) | GET `/api/me/careers`, skills in GET `/api/me` |
| Projects, filters, status counts | GET `/api/projects` |
| Project creation / detail / cancellation before start | POST `/api/projects`, GET/DELETE `/api/projects/{projectId}` |
| Customer selector | GET `/api/customers` |
| Assignable employees | GET `/api/employees?jobGroup=개발&status=재직` |
| Full assignment history and current distinct headcount | GET `/api/projects/{projectId}/assignments?current=false` |
| Assignment creation / cancellation before start | POST `/api/projects/{projectId}/assignments`, DELETE `/api/assignments/{assignmentId}` |
| Personal history / written or entered evaluations | GET `/api/history/me`, GET `/api/evaluations/me` |
| Employee search / details / two-level role management | GET `/api/employees`, GET `/api/employees/{employeeId}`, PATCH `/api/employees/{employeeId}/auth-level` |
| Manager password reset / retirement or restoration | POST `/api/employees/{employeeId}/password-reset`, PATCH `/api/employees/{employeeId}/status` |

Signup sends an email in `loginId`, an issued eight-digit `employeeId`, `employeeName`, `rrn`, `finalEducation`, `hireDate`, `jobGroup`, and `password`. Confirmation is validated locally and not sent. Education uses `고졸 이하`; assignment roles are `PM`, `PL`, `분석가`, `설계자`, `프로그래머`, `테스터`.

Project IDs and current headcounts come from the server. Status codes are translated into Korean labels. Assignment checks allow separate periods for the same employee/role, reject overlapping inclusive dates and another PM, and respect hire dates and the project's actual end date. Server checks remain authoritative, including concurrent changes and 409 responses.

Manager-only screens derive from the server's `authLevel`. The server independently checks each API. A protected 401 returns to login, while 403/409 show server errors. Password recovery directs the employee to management; it does not pretend to send an email. Retirement preserves records instead of deleting an employee.

## Verification

```bash
npm test
npm run lint
npm run build
```

Unit tests cover cookie-bearing requests, request field types, 204 responses, 401/403/409, network/invalid responses, query encoding, password rules, roles, and assignment dates/overlaps/PM restrictions. Run backend tests separately from the repository root with `mvn test`.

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

## Scope remaining

This PR integrates the screens already present and replaces their demo behavior. It does not claim to implement every screen in the allocation workbook. Career/skill editing, full HR editing, customer/contact administration, manager evaluation reports, project editing/suspension, and assignment period editing remain separate UI work. Their available APIs can be connected in later changes.

Evaluation creation (C-12), its participant/contact helpers (C-10/11), and incentive data (C-18) now have backend implementations in this branch. Their UI flows still need to be connected. See `../docs/C_개발현황과_연동.md` for the request/response contract and access rules. These changes still need team review and Oracle integration verification.

The C-only Swagger demo at port 8081 uses a limited temporary schema and is not a substitute for an A/B/C integration test against Oracle.
