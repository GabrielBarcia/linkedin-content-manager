# Sprint 1 — Infrastructure & Component Shell
## Styrvik LinkedIn Content Engine

| Field | Value |
|---|---|
| **Sprint** | S1 |
| **Date** | 2026-04-06 |
| **Status** | Approved |
| **Author** | Product Owner |
| **Input documents** | PRD v1.12, sprint_plan v2.0, dashboard.html |

---

## Sprint Goal

Gabriel can launch the fully isolated Docker network consisting of PostgreSQL, Next.js, and FastAPI from a single command, and view the generic dashboard layout rendering cleanly in the browser.

---

## Carry-Forwards from Sprint 0

No carry-forwards.

---

## Pre-Sprint Prerequisites

No pre-sprint prerequisites. (Architectural planning was fully completed prior to Sprint 1 kick-off).

---

## 1. Foundation Engine (Backend Layer)

Scaffold the root Python backend and the necessary Docker integrations to form the base environment.

### 1.1 Docker & FastAPI Initialization

| Task | Status | Notes |
|---|---|---|
| **GREEN** — Generate `docker-compose.yml` with db, backend, frontend | ⬜ | |
| **GREEN** — Implement basic FastAPI shell in `/backend` ensuring connectivity | ⬜ | |

### 1.2 Database Orchestration

| Task | Status | Notes |
|---|---|---|
| **GREEN** — Map `schema.sql` via initialization scripts to PostgreSQL | ⬜ | |

---

## 2. Global UI Shell (Frontend Layer)

Implement the overarching visual frame from `dashboard.html` without business logic.

### 2.1 Next.js Environment

| Task | Status | Notes |
|---|---|---|
| **GREEN** — Scaffold React/Tailwind base in `/frontend` | ⬜ | |
| **GREEN** — Create abstract `Layout.tsx` handling top navigation bar | ⬜ | |

---

## Master Task List

| ID | Priority | Agent | Description | Status | Notes |
|---|---|---|---|---|---|
| S1-01 | P0 | Full-Stack Dev | Initialize `docker-compose.yml` mapping PostgreSQL port 5432. | ⬜ | |
| S1-02 | P0 | Full-Stack Dev | Setup `/backend` with `Dockerfile`, `requirements.txt`, and basic `main.py` (FastAPI). Link to compose. | ⬜ | |
| S1-03 | P0 | Full-Stack Dev | Link `schema.sql` to PostgreSQL container's initialization sequence. | ⬜ | |
| S1-04 | P0 | Full-Stack Dev | Setup `/frontend` with Next.js 15, `Dockerfile` and link to compose (Bind to 4001). | ⬜ | |
| S1-05 | P0 | Full-Stack Dev | Translate `dashboard.html` Header component to `src/app/layout.tsx`. | ⬜ | |

**Priority guide:**
- **P0** — Must deliver this sprint. Sprint does not close without these.
- **P1** — Deliver if P0 complete with capacity remaining.
- **P2** — Explicitly deferred to Sprint {N+1}.

---

## Definition of Done

- [ ] All P0 tasks complete
- [ ] `npx vitest run` inside `frontend/` (if UI tests present) → 0 failures
- [ ] QA Engineer recommends sprint closure in `sprint1_qa_review.md`
- [ ] `Docs/sprint1_qa_review.md` written and complete
- [ ] `Docs/sprint1_bug_report.md` written — no open P0 bugs
- [ ] All deferred P1/P2 items listed in the next sprint's carry-forwards
- [ ] `Docs/sprint1.md` status set to **Complete**
