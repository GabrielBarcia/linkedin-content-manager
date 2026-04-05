# Architecture Specification
## Styrvik Launch Control

| Field | Value |
|---|---|
| **Version** | 2.0 |
| **Date** | 2026-03-17 |
| **Status** | Approved |
| **Author** | Tech Lead |
| **Input** | PRD v1.5, User_Stories.md v1.3, Design_System.md v1.0 |

---

## 1. Tech Stack

### 1.1 Selected Stack

| Layer | Technology | Version |
|---|---|---|
| Full-stack framework | Next.js (App Router) | 15 |
| Language | TypeScript | 5 |
| UI library | React | 19 |
| Database | PostgreSQL | 15 (pre-installed locally) |
| Database driver | pg (node-postgres) | latest stable |
| Input validation | Zod | latest stable |
| Runtime (Next.js prerequisite) | Node.js | 24 (pre-installed) |
| API integration testing | Vitest | latest stable |
| Component testing | Vitest + @testing-library/react + happy-dom | latest stable |
| E2E testing | Playwright | Deferred — not required for v1.0 (see §6) |
| CSS methodology | Custom CSS variables | — |

### 1.2 Stack Evaluation

PRD §10 states *"Local server process (e.g., Node.js/Express) exposes a REST API"*. The phrase "e.g." makes Node.js/Express an illustrative example, not a mandate. The actual requirements are: a local server process, a REST API surface, and PostgreSQL as the data store. Framework selection is unconstrained.

Three options were evaluated:

| Option | Single process | Dev complexity | Fit for this app |
|---|---|---|---|
| **Next.js 15 (App Router)** ← selected | Yes | Low | Excellent |
| Node.js + Express + React (Vite) | No (2 processes) | Medium | Good |
| Python FastAPI + React | No | High (new runtime) | Good |

**Next.js is selected** for the following reasons. Node.js v24 is already installed on Gabriel's machine; Next.js runs on Node.js, so no new runtime is required.

1. **Single process in dev and production.** `npm run dev` starts one server on one port. No `concurrently`, no Vite dev proxy, no two-tsconfig setup. For a solo developer running a local tool, this removes meaningful friction.
2. **API Route Handlers replace Express.** Next.js Route Handlers (`route.ts` files) export named `GET`, `POST`, `PUT`, `DELETE` functions. The external API surface is identical to what `API_Contract.md` specifies. The implementation is slightly different from Express but equally capable.
3. **Static routes beat dynamic routes.** Next.js resolves `/api/plan/rows/sort` before `/api/plan/rows/[id]` by filesystem structure, eliminating the ordering bug that requires explicit attention in Express.
4. **TypeScript is first-class.** No `tsconfig.server.json` + `tsconfig.json` split. One `tsconfig.json` covers the whole project.
5. **`use client` / server boundary is explicit.** All database access and service logic lives in Route Handlers (server-only). All interactive UI components are marked `'use client'`. This boundary is enforced at the framework level, not by convention.

**Why not Express + React:** The two-process dev model (Express on 3001, Vite on 5173 with proxy) adds setup complexity for no functional gain. The Vite proxy eliminates CORS in dev but is an additional configuration layer that disappears with Next.js.

**Database and algorithms are framework-independent.** The CPM algorithm, working calendar arithmetic, readiness signal queries, and the `pg` driver are all plain TypeScript. They are unchanged regardless of whether the HTTP layer is Express or Next.js.

**PostgreSQL + raw pg driver (no ORM):** The readiness signal queries join across `solution_requirements`, `plan_row_requirements`, `plan_rows`, and dates — complex enough that an ORM would obscure intent without adding safety. Raw parameterised SQL keeps query logic readable, reviewable, and testable in isolation.

**Zod:** Server-side validation in every Route Handler. Zod schemas derive TypeScript types via `z.infer<>`, eliminating a parallel set of manually maintained interfaces for request bodies.

**Custom CSS variables (no Tailwind):** `Design_System.md` defines the full token system as CSS custom properties. Injecting Tailwind on top would create a parallel styling system. The CSS variable approach is the correct implementation target.

---

## 2. Folder and File Structure

All application code lives under `/app`. This structure is mandatory — the Full-Stack Developer must not deviate without an approved architecture change.

```
/app
  /src
    /app                          ← Next.js App Router root
      layout.tsx                  ← Root layout: Sidebar + Header shell
      page.tsx                    ← Redirects to /launch-plan

      /launch-plan
        page.tsx
      /readiness
        page.tsx
      /requirements
        page.tsx
      /solutions
        page.tsx
      /coverage
        page.tsx
      /criteria
        page.tsx

      /api                        ← All REST API Route Handlers
        /requirements
          route.ts                ← GET (list), POST (create)
          /[id]
            route.ts              ← GET, PUT, DELETE
        /solutions
          route.ts                ← GET (list), POST (create)
          /[id]
            route.ts              ← GET, PUT, DELETE
            /requirements
              route.ts            ← POST (add link)
              /[reqId]
                route.ts          ← DELETE (remove link)
            /scores
              route.ts            ← PUT (bulk upsert)
        /criteria
          route.ts                ← GET (list), POST (create)
          /[id]
            route.ts              ← PUT, DELETE
        /plan
          /rows
            route.ts              ← GET (list), POST (create)
            /sort
              route.ts            ← PUT (reorder) — static; resolved before /[id]
            /[id]
              route.ts            ← GET, PUT, DELETE
              /dependencies
                route.ts          ← POST (add)
                /[predecessorId]
                  route.ts        ← DELETE (remove)
              /requirements
                route.ts          ← POST (add link)
                /[reqId]
                  route.ts        ← DELETE (remove link)
        /readiness
          route.ts                ← GET (all signals + summary)
        /coverage
          route.ts                ← GET (coverage aggregation)
        /calendar
          route.ts                ← GET (full calendar)
          /workweek
            route.ts              ← PUT (update workweek)
          /non-working-dates
            route.ts              ← POST (add date)
            /[date]
              route.ts            ← DELETE (remove date)
        /export
          route.ts                ← GET (export JSON), POST (import JSON) [P1]

    /components
      /common
        Button.tsx
        Badge.tsx
        StatusBadge.tsx
        Table.tsx
        SlidePanel.tsx
        Modal.tsx
        ConfirmDialog.tsx
      /plan
        PlanTable.tsx
        GanttChart.tsx
        PlanRow.tsx
        DependencyArrow.tsx
        GroupRow.tsx
        MilestoneRow.tsx
        WorkingCalendarModal.tsx
      /readiness
        ReadinessDashboard.tsx
        ReadinessRow.tsx
        SignalBadge.tsx
      /solutions
        SolutionList.tsx
        SolutionDetail.tsx
        ScoringTable.tsx
        CoverageView.tsx
      /requirements
        RequirementList.tsx
        RequirementDetail.tsx
        RequirementForm.tsx

    /hooks                        ← Client-side data hooks ('use client' components only)
      usePlan.ts
      useReadiness.ts
      useSolutions.ts
      useRequirements.ts
      useCriteria.ts

    /lib                          ← Pure functions; usable on client and server
      criticalPath.ts             ← CPM graph algorithm (framework-independent)
      workingCalendar.ts          ← Working day count and date arithmetic
      scoring.ts                  ← Weighted score calculation
      api.ts                      ← Typed fetch wrapper; base URL /api

    /types
      index.ts                    ← All TypeScript interfaces (single source of truth)

    /db                           ← Server-only; never imported by 'use client' code
      connection.ts               ← pg Pool singleton; reads DATABASE_URL from env
      seed.ts                     ← Pre-loads BRD requirements + Norwegian holidays

    /services                     ← Server-only business logic
      criticalPath.ts             ← CPM service: loads rows from DB, runs algorithm
      workingCalendar.ts          ← Calendar service: date recalculation on change
      readinessSignals.ts         ← Computes four readiness signals via SQL

    /styles
      global.css                  ← :root CSS variable declarations (Design_System.md)
      components.css              ← Shared component-level styles

  package.json
  next.config.ts                  ← Next.js config (no special overrides needed for v1.0)
  tsconfig.json                   ← Single TS config: strict true, path aliases
  .env.local                      ← Local environment variables (not committed)
  .env.local.example              ← Template (committed)
  .gitignore
```

### 2.1 Key Structural Decisions

**`/src/types/index.ts` is the single source of truth.** All TypeScript interfaces for API request/response shapes, domain entities, and shared enums live here. Both Route Handlers and client components import from `@/types`. No type duplication.

**`/db` and `/services` are server-only.** These directories are never imported by any `'use client'` component. The `pg` Pool and all SQL queries stay on the server. If a developer accidentally imports a db module in a client component, Next.js will throw an error — the boundary is enforced by the framework.

**Route Handlers own HTTP concerns only.** Each `route.ts` parses the request, runs Zod validation, calls a service or db function, and returns a `NextResponse`. Business logic (CPM, calendar arithmetic, readiness computation) lives exclusively in `/services`.

**`/lib` is isomorphic.** Functions in `/lib` run on both client and server. The CPM algorithm in `/lib/criticalPath.ts` is the same logic used in both the server service (`/services/criticalPath.ts` calls it) and the client hook (`usePlan.ts` calls it for immediate UI feedback before the server confirms).

**Hooks are the client's data layer.** Each hook in `/hooks` manages one domain: fetches, mutations, and local state. Pages and components never call `fetch` directly.

---

## 3. API Design

See `Docs/API_Contract.md` for the full endpoint specification. All routes are prefixed with `/api`. Authentication is not required on any route (PRD §9 — local machine only).

The API surface is identical regardless of whether the implementation layer is Express or Next.js Route Handlers. `API_Contract.md` does not need to change.

---

## 4. Database Schema

See `Docs/schema.sql` for the complete PostgreSQL DDL. Targets PostgreSQL 15 (confirmed installed). Uses `gen_random_uuid()` built-in since PostgreSQL 13 — no extension required.

### 4.1 Entity Summary

| Table | Purpose |
|---|---|
| `requirements` | Business requirements; pre-seeded from BRD v2.2 |
| `solutions` | Solution options under evaluation |
| `solution_requirements` | Many-to-many: solution covers requirement |
| `evaluation_criteria` | Weighted scoring criteria |
| `solution_scores` | Score per solution per criterion (1–5) |
| `plan_rows` | All plan rows: tasks, groups, milestones |
| `plan_row_dependencies` | Finish-to-start dependencies with optional lag |
| `plan_row_requirements` | Many-to-many: plan row fulfils requirement |
| `working_calendar` | Singleton; workweek boolean array |
| `non_working_dates` | Individual non-working dates (public holidays + custom) |

### 4.2 Computed vs. Stored

The following values are **computed at read time** and never stored:

| Computed value | Computed by |
|---|---|
| `solutionIdentified` readiness signal | `readinessSignals.ts` service via SQL |
| `solutionSelected` readiness signal | `readinessSignals.ts` service via SQL |
| `inPlan` readiness signal | `readinessSignals.ts` service via SQL |
| `onTrack` readiness signal | `readinessSignals.ts` service via SQL |
| `isCritical` (CPM result) | `criticalPath.ts` service |
| Group `startDate`, `endDate`, `status` | Derived from children in service layer |
| `weightedScore` for solutions | `scoring.ts` (client) / service layer (server) |

### 4.3 Solution-Centric Decision Model

**Decision storage location.** The `decision_status` field (`'Selected'` | `'Rejected'` | `null`) and `rationale_note` field live on the `solutions` table. They are never stored on `solution_requirements` or any join table. One write to `solutions` records a decision; no auxiliary tables are updated for the decision itself.

**Cascade logic runs in the API route handler.** When `PUT /api/solutions/:id` receives `decision_status = 'Selected'`, the route handler executes the following steps atomically within a single database transaction:

1. Update `decision_status = 'Selected'` and `rationale_note` on the target solution.
2. Query `solution_requirements` to find all BR IDs linked to this solution.
3. Query `solution_requirements` again to find all other solution IDs that share at least one of those BR IDs.
4. Update `decision_status = 'Rejected'` and `rationale_note = 'Rejected in favour of [solution name]'` on every competing solution found in step 3.

This logic lives in the `/app/api/solutions/[id]/route.ts` handler (or in a service called from it). It does not belong in a trigger, a stored procedure, or the client.

**`solutionSelected` is always derived, never stored.** The readiness signal `solutionSelected` for a BR is computed at read time by checking whether any solution linked to that BR via `solution_requirements` has `decision_status = 'Selected'`. This computation is performed by `readinessSignals.ts`. There is no `solution_selected` boolean column anywhere in the schema.

**Gap detection is a derived read, not a stored flag.** After a selection event, any BR whose linked solutions were all auto-rejected has no remaining selected solution. This gap state is detected at read time by the same derived query — no separate gap table, flag, or background job is required. The GET /api/readiness and GET /api/coverage endpoints surface these gaps on every request.

---

## 5. Deployment Strategy

### 5.1 Development

```
npm run dev
```

The `npm run dev` script runs `next dev --hostname 127.0.0.1`. This binds the development server to `127.0.0.1` (localhost) only — by default Next.js binds to `0.0.0.0`, which would expose the app to other machines on the local network. The `--hostname` flag is mandatory.

Starts the Next.js development server on **port 4000**. One process. Both the React UI and all `/api/*` Route Handlers are served from the same server. No proxy configuration. No `concurrently`. Hot Module Replacement for UI changes; Route Handler changes reload automatically.

### 5.2 Production Build

```
npm run build
```

Next.js compiles the full application — Route Handlers, React components, and static assets — into an optimised production bundle in `.next/`.

### 5.3 Production Start

```
npm start
```

The `npm start` script runs `next start --hostname 127.0.0.1`. Same binding requirement as development — `127.0.0.1` only. Starts the Next.js production server on **port 4000**. Serves the React SPA and all `/api/*` routes from a single process. No separate static file serving configuration needed.

### 5.4 Database Setup (First Run)

```
npm run db:setup
```

Performs three operations in sequence:

1. Creates the `styrvik_launch_control` database if it does not exist.
2. Executes `Docs/schema.sql` to create all tables, sequences, indexes, and the calendar singleton seed row.
3. Runs `src/db/seed.ts` to insert all BRD requirements and Norwegian public holidays for the current and following year.

This script is idempotent — safe to re-run on an already-initialised database.

### 5.5 Environment Variables

Next.js reads server-side variables from `.env.local` (not committed). Copy `.env.local.example` and populate before running.

```
DATABASE_URL=postgresql://localhost:5432/styrvik_launch_control
PORT=4000
NODE_ENV=development
```

| Variable | Required | Notes |
|---|---|---|
| `DATABASE_URL` | Yes | PostgreSQL connection string — server-only, no `NEXT_PUBLIC_` prefix |
| `PORT` | No | Defaults to 4000 |
| `NODE_ENV` | No | `development` or `production`; controls error detail in responses |

`DATABASE_URL` must never carry the `NEXT_PUBLIC_` prefix — doing so would expose the connection string to the browser bundle.

### 5.6 No External Deployment

This application runs on Gabriel's local machine only (PRD §10). No cloud hosting, no Docker, no CI/CD pipeline.

- Start: `npm start` (or `npm run dev` during development)
- Stop: Ctrl+C in the terminal
- Data persistence: PostgreSQL local instance; `pg_dump` for backup

If a future hosting requirement emerges, Next.js has a direct deployment path to Vercel, any Node.js-capable VPS, or a Docker container without architectural changes.

---

## 6. Testing Strategy

### 6.1 Philosophy

This application has three testable layers. Each layer has a different risk profile and therefore a different testing approach. Over-testing the UI layer is as harmful as under-testing the API layer — it adds maintenance burden without proportional safety.

| Layer | Risk | Approach |
|---|---|---|
| API (Route Handlers) | High — DB queries, validation, response contracts | Integration tests against real DB |
| Components | Medium — non-trivial state logic only | Component tests scoped to behaviour, not structure |
| E2E (browser) | Low — single user, local tool | Deferred; manual verification sufficient for v1.0 |

### 6.2 API Integration Tests

**Framework:** Vitest (Node environment, real PostgreSQL)

**Location convention:** Co-located with the route under `__tests__/`:
```
/src/app/api/requirements/__tests__/requirements.test.ts
/src/app/api/solutions/__tests__/solutions.test.ts
```
Each module gets its own `__tests__` folder when its route is implemented.

**What to test:**
- Happy path: correct status code + response body shape
- Validation errors: 400 with field-level details
- Not-found: 404 on unknown ID
- Conflict: 409 on duplicate ID
- Filter params: correct filtering + 400 on invalid enum values
- Response body shape pinned against API contract

**What not to test:** CSS, rendering, HTML structure.

**Config:** `vitest.config.ts` `environment: 'node'` — current default.

### 6.3 Component Tests

**Framework:** Vitest + `@testing-library/react` + `happy-dom`

**Why `happy-dom` over `jsdom`:** Faster, lighter, better React 19 compatibility, and native to the Vitest ecosystem. `jsdom` is the Jest-era default; it adds unnecessary weight in a Vitest project.

**Location convention:** Co-located with the component under `__tests__/`:
```
/src/components/requirements/__tests__/RequirementForm.test.tsx
```

**Vitest config:** Component test files require a separate environment declaration. Add a per-file override via Vitest's `environmentMatchGlobs` in `vitest.config.ts`:
```ts
environmentMatchGlobs: [
  ['**/components/**/*.test.tsx', 'happy-dom'],
]
```
The API integration tests remain in the `node` environment. No separate config file needed.

**Scope — what warrants a component test:**

| Test | Why |
|---|---|
| Form state initializes correctly from `initial` prop | Root cause of Sprint 1 stale-data bug — regression gate |
| Opening a different requirement shows that requirement's data | Direct regression for the `key` prop fix |
| ID field is hidden in edit mode, visible in create mode | Conditional rendering with branching logic |
| Form submits the correct payload shape (create vs. edit) | Non-trivial fork in `handleSubmit` |
| Client-side validation errors appear for invalid ID / empty description | Validation logic is non-trivial |

**Scope — what does NOT warrant a component test:**

- That a `<select>` renders the correct `<option>` elements
- Snapshot tests of rendered HTML
- CSS class assertions
- That a button exists on the page

**Rule of thumb:** If the behaviour involves React state transitions, conditional rendering logic, or a fork in the submit path — test it. If it is purely structural markup — do not.

### 6.4 E2E Tests

Playwright is listed in the stack as a future option. It is **not required for v1.0**. This is a single-user local tool; the cost of maintaining a browser test suite outweighs the benefit at this scale. The decision should be revisited if the app grows to multiple users or is deployed externally.

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-17 | Tech Lead | Initial architecture specification: Express + React (Vite). |
| v2.0 | 2026-03-17 | Tech Lead | Switched to Next.js 15 (App Router). PRD §10 cites Node.js/Express as an example only — not a mandate. Next.js selected for single-process simplicity. Folder structure, rationale, and deployment strategy fully rewritten. |
| v2.1 | 2026-03-17 | Tech Lead | Resolved TL-01–TL-07: relabelled Node.js row as prerequisite (TL-04); folded Node.js note into intro, renumbered reasons (TL-05); corrected server boundary enforcement wording (TL-06); added `--hostname 127.0.0.1` to dev and prod start commands (TL-01). Security_Policy.md updated separately for TL-02, TL-03. |
| v2.2 | 2026-03-17 | Tech Lead | Changed application port from 3000 to 4000 to avoid conflicts with common development tools. |
| v2.3 | 2026-03-17 | Tech Lead | Added §6 Testing Strategy. Formalised three-layer testing philosophy (API integration, component, E2E). Replaced `jsdom` with `happy-dom` for component tests; documented `environmentMatchGlobs` config pattern. Scoped component test coverage to non-trivial state logic only. E2E (Playwright) formally deferred for v1.0. Stack table updated to reflect actual testing layers. |
| v2.4 | 2026-03-18 | Full-Stack Developer | CF-03: Corrected §6.3 environmentMatchGlobs example pattern from src/components/… to **/components/… to match working Windows-compatible config. |
| v2.5 | 2026-03-18 | Tech Lead | Added §4.3 Solution-Centric Decision Model: documented that `decision_status` is stored on `solutions` (not on a join table), auto-rejection cascade runs in the PUT /api/solutions/:id route handler within a single DB transaction, `solutionSelected` is always derived at read time (never stored), and gap detection is a derived read with no stored flag or background job. |
