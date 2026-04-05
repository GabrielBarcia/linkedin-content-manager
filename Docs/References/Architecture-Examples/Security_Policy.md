# Security Policy
## Styrvik Launch Control

| Field | Value |
|---|---|
| **Version** | 1.0 |
| **Date** | 2026-03-17 |
| **Status** | Approved |
| **Author** | Tech Lead |
| **Scope** | Local single-user web application; no external network exposure |

---

## 1. Authentication and Authorization

This application has no authentication layer. The PRD explicitly excludes multi-user access control (PRD §9). The threat model is a single user running the application on their own machine.

**Access control mechanism:** Network binding. The Next.js server is started with the `--hostname 127.0.0.1` flag in both development and production:

```
# Development
next dev --hostname 127.0.0.1

# Production
next start --hostname 127.0.0.1
```

By default, Next.js binds to `0.0.0.0` (all interfaces). The `--hostname` flag restricts the server to loopback only, preventing any other machine on the local network from reaching the application. This flag is mandatory and must be present in the `dev` and `start` scripts in `package.json`. There is no session management, no JWT, no cookies, and no OAuth integration.

**CORS:** Not applicable. The React UI and all `/api/*` Route Handlers are served from the same origin (port 3000). Same-origin requests do not trigger the browser's CORS policy. No CORS middleware is needed, and the absence of a CORS configuration is correct — adding a permissive CORS policy would be a misconfiguration for a local single-user tool.

---

## 2. Input Validation

All mutating endpoints (`POST`, `PUT`, `DELETE` with body) pass through the `validate.ts` middleware before the route handler executes. The middleware applies a Zod schema to `req.body` (or `req.query` where applicable). If validation fails, the middleware returns `400` with structured field-level error details from Zod and the route handler is never called.

### 2.1 Field-Level Rules

| Field type | Rule |
|---|---|
| Requirement ID | Matches regex `/^[A-Z]{2,3}-\d{2,3}$/` (e.g. `LC-01`, `ACC-123`) |
| Score | Integer, 1–5 inclusive |
| Weight | Numeric (decimal allowed), 0–100 inclusive |
| Duration | Positive integer (working days); zero and negative are rejected |
| Date strings | ISO 8601 format `YYYY-MM-DD`; parsed and validated as a real calendar date |
| Status (task) | Zod enum: `Not started`, `In progress`, `Done`, `Blocked` |
| Status (milestone) | Zod enum: `Not reached`, `Reached` |
| Decision status | Zod enum: `Under evaluation`, `Selected`, `Rejected` |
| Priority | Zod enum: `P0`, `P1`, `P2` |
| Effort | Zod enum: `Low`, `Medium`, `High` |
| Scheduling mode | Zod enum: `duration`, `endDate` |
| Row type | Zod enum: `task`, `group`, `milestone` |
| UUID fields | Validated as UUID v4 format using `z.string().uuid()` |
| `work_week` | Array of exactly 7 booleans; validated with `z.array(z.boolean()).length(7)` |
| Lag (dependency) | Integer, −365 to 365 inclusive |
| `title` | String, trimmed, max 500 characters |
| `name` | String, trimmed, max 255 characters |
| `description`, `notes`, `rationale_note` | String, trimmed, max 5000 characters |
| `label` (non-working date) | String, trimmed, max 255 characters |

### 2.2 Validation Error Response

```json
{
  "error": "Validation failed",
  "details": [
    { "field": "score", "message": "Number must be less than or equal to 5" }
  ]
}
```

---

## 3. SQL Injection Prevention

All database queries use the parameterized query interface of the `pg` (node-postgres) driver. Values are never interpolated into SQL strings via template literals or string concatenation.

**Correct pattern (enforced):**
```ts
await pool.query('SELECT * FROM requirements WHERE id = $1', [id]);
```

**Prohibited pattern:**
```ts
// NEVER
await pool.query(`SELECT * FROM requirements WHERE id = '${id}'`);
```

All query logic is centralised in `/src/db/` and `/src/app/api/` (Route Handlers). No ad-hoc query construction is permitted outside these directories. Code review must verify that no raw string concatenation is present in any SQL-executing code path.

---

## 4. OWASP Top 10 Considerations

### A01 — Broken Access Control
**Risk level: None.** The server binds to `127.0.0.1` only. No network-level access from other machines or the public internet is possible. There are no user roles, no admin endpoints, and no per-resource ownership checks because there is only one user.

### A02 — Cryptographic Failures
**Risk level: None.** No sensitive data is stored. The database contains only business planning data (requirement descriptions, solution names, project plan dates). There are no passwords, authentication tokens, personal identifiable information (PII), or financial data. No encryption at the application layer is required. OS-level disk encryption (e.g. BitLocker) is the owner's responsibility and is outside application scope.

### A03 — Injection
**Risk level: Mitigated.** Parameterized queries are mandatory for all database access (see Section 3). Zod validation at the middleware layer prevents malformed or overlong inputs from reaching route handlers or the database. No shell commands, LDAP queries, or XML parsing are executed by the application.

### A04 — Insecure Design
**Risk level: None.** The application processes no financial transactions, no personal data, and has no external integrations or outbound API calls. The single-user local design eliminates multi-tenancy and privilege escalation as design concerns.

### A05 — Security Misconfiguration
**Risk level: Low; mitigated.**
- Next.js removes the `X-Powered-By` header by default. Additional secure response headers (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`) are configured in the `headers()` function in `next.config.ts`.
- `NODE_ENV=production` disables verbose error responses and stack traces in the HTTP response body.
- Port binding to `127.0.0.1` (not `0.0.0.0`) is enforced via the `--hostname 127.0.0.1` flag in the `dev` and `start` npm scripts.
- No directory listing, no debug endpoints, and no admin interfaces are exposed.

### A06 — Vulnerable and Outdated Components
**Risk level: Low; managed.**
- `npm audit` is run as part of the development setup and should be re-run before any production start.
- All dependencies are pinned in `package-lock.json` and installed via `npm ci` (not `npm install`) to guarantee reproducible installs.
- The `package-lock.json` file is committed to version control.

### A07 — Identification and Authentication Failures
**Not applicable.** There is no authentication system.

### A08 — Software and Data Integrity Failures
**Risk level: Low; mitigated.**
- `package-lock.json` is committed and `npm ci` is used for installs, ensuring the exact dependency tree is reproducible.
- No automatic package updates or external update mechanisms are in place.
- The import endpoint (`POST /api/import`) validates the payload shape with Zod before any database writes occur.

### A09 — Security Logging and Monitoring Failures
**Risk level: Low; acceptable for scope.**
- All Route Handlers wrap logic in `try/catch`. Caught errors are logged to `stderr` via `console.error` and returned as structured JSON responses. A shared `handleError` utility in `/src/lib/` centralises the response format to prevent accidental stack trace leakage.
- Next.js logs incoming requests to the console in development automatically. No additional request logging library is needed.
- No sensitive data (query parameters, request bodies, database contents) is written to logs.
- Stack traces are logged to server `stderr` only; they are never included in HTTP responses in production. In development (`NODE_ENV=development`), the full error message and stack trace are returned in the response body to assist debugging — see §6.

### A10 — Server-Side Request Forgery (SSRF)
**Not applicable.** The server makes no outbound HTTP requests. All operations are local (PostgreSQL queries, file system reads for static assets). There are no URL-fetching features, webhook calls, or external API integrations.

---

## 5. Data Backup

Application data resides in a local PostgreSQL instance. No automated backup is included in v1.0.

**Recommended backup procedure:**
```bash
pg_dump styrvik_launch_control > backup_$(date +%Y%m%d).sql
```

This should be run daily and the output stored outside the application directory (e.g. a separate folder or cloud-synced drive).

The P1 Export feature (`GET /api/export`) provides an application-level JSON backup that captures all data in a portable format. This is a manual, on-demand backup; it does not replace a database-level `pg_dump`.

---

## 6. Error Handling

Next.js Route Handlers do not use a global error propagation mechanism (no `next(err)` pattern). Each Route Handler wraps its logic in a `try/catch` block. A shared `handleError(error, request)` utility function in `/src/lib/handleError.ts` centralises the response format.

**Production behaviour (`NODE_ENV=production`):**
```json
{ "error": "Internal server error" }
```
HTTP status `500`. No stack trace, no SQL details, no internal message text in the response.

**Development behaviour (`NODE_ENV=development`):**
```json
{ "error": "column \"foo\" does not exist", "stack": "..." }
```
The full error message and stack trace are returned to assist debugging. This response format must never appear in production.

Validation errors from Zod are handled before the main handler logic executes; they return `400` directly with structured field-level details (see Section 2.2) and do not reach the `handleError` utility.

---

## 7. Environment Configuration

Next.js loads environment variables natively from `.env.local` at startup — no `dotenv` package is required. The `.env.local` file is excluded from version control via `.gitignore`.

The `.env.local.example` file is committed with placeholder values and no real secrets:
```
DATABASE_URL=postgresql://localhost:5432/styrvik_launch_control
PORT=4000
NODE_ENV=development
```

Variables without the `NEXT_PUBLIC_` prefix are server-only and are never exposed to the browser bundle. `DATABASE_URL` must never carry the `NEXT_PUBLIC_` prefix.

No secrets, API keys, passwords, or tokens are stored in the codebase at any time. The only sensitive value in the environment is `DATABASE_URL`, which contains only a localhost connection string with no password (relying on PostgreSQL peer/trust authentication for local connections).

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-17 | Tech Lead | Initial security policy. |
| v1.1 | 2026-03-17 | Tech Lead | Resolved TL-02 and TL-03: replaced all Express-era references with Next.js equivalents. §1 access control rewritten for `--hostname` flag and same-origin CORS note. §3 paths updated to `/src/db/` and `/src/app/api/`. §4 A05 helmet replaced with Next.js headers config. §6 error handler rewritten for Route Handler try/catch pattern. §7 dotenv replaced with Next.js native `.env.local` loading. |
| v1.2 | 2026-03-17 | Tech Lead | Changed application port from 3000 to 4000. |
| v1.3 | 2026-03-17 | QA Engineer | OBS-07: Amended A09 to clarify stack trace suppression applies in production only; added cross-reference to §6 which documents the dev-mode behaviour. Removes self-contradiction between A09 and §6. |
