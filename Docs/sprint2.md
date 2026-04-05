# Sprint 2 — Database Initialization & Pipeline API
## Styrvik LinkedIn Content Engine

| Field | Value |
|---|---|
| **Sprint** | S2 |
| **Date** | 2026-04-06 |
| **Status** | Complete |
| **Author** | Product Owner |
| **Input documents** | PRD v1.12, sprint_plan v2.0, API_Contract.md, schema.sql, Sprint1 QA & Bug logs |

---

## Sprint Goal

Gabriel can query the `GET /pipeline/drafts` API and update their states via `PUT /pipeline/drafts/{id}/status` against a live PostgreSQL database interacting through Python asyncpg.

---

## Carry-Forwards from Sprint 1

No carry-forwards.

| ID | Priority | Description | Original Sprint | Notes |
|---|---|---|---|---|

---

## Pre-Sprint Prerequisites

No pre-sprint prerequisites. (API and schema existing in API_Contract.md and schema.sql are verified).

| ID | Owner | Task | Status | Notes |
|---|---|---|---|---|

---

## Database Connection & API Layer

Implementation of the fundamental PostgreSQL state machine for Drafts management via FastAPI and asyncpg.

### Backend Pipeline API (TDD)

All backend endpoints map to requirements in Module 3 (Staging and State Machine). File location will be `/apps/backend/...`.

| Task | Status | Notes |
|---|---|---|
| **RED** — Write failing tests for Database Connection and setup | ✅ | |
| **GREEN** — Implement asyncpg dependency and connection lifecycle | ✅ | |
| **RED** — Write failing tests for `GET /pipeline/drafts` | ✅ | |
| **GREEN** — Implement `GET /pipeline/drafts` | ✅ | |
| **RED** — Write failing tests for `PUT /pipeline/drafts/{id}/status` | ✅ | |
| **GREEN** — Implement `PUT /pipeline/drafts/{id}/status` | ✅ | |
| All tests pass | ✅ | |

### Database Initialization

| Task | Status | Notes |
|---|---|---|
| Execute `schema.sql` properly inside PostgreSQL docker initialization / asyncpg | ✅ | Done externally via db bootstrap |

---

## Master Task List

| ID | Priority | Agent | Description | Status | Notes |
|---|---|---|---|---|---|
| S2-01 | P0 | Full-Stack Dev | Implement `asyncpg` dependency and backend database connection lifecycle. | ✅ | |
| S2-02 | P0 | Full-Stack Dev | Write logic for `GET /pipeline/drafts` endpoint retrieving from `content_drafts` table. | ✅ | |
| S2-03 | P0 | Full-Stack Dev | Write logic for `PUT /pipeline/drafts/{id}/status` to update the Kanban state. | ✅ | |
| S2-04 | P0 | QA Engineer | Verify endpoints with Pytest via automated suite. | ✅ | |

**Priority guide:**
- **P0** — Must deliver this sprint. Sprint does not close without these.
- **P1** — Deliver if P0 complete with capacity remaining.
- **P2** — Explicitly deferred to Sprint 3.

---

## Definition of Done

- [x] All P0 tasks complete
- [x] Backend tests run successfully via pytest
- [x] QA Engineer recommends sprint closure in `sprint2_qa_review.md`
- [x] `Docs/sprint2_qa_review.md` written and complete
- [x] `Docs/sprint2_bug_report.md` written — no open P0 bugs
- [x] All deferred P1/P2 items listed in the next sprint's carry-forwards
- [x] Product Owner has verified all individual sub-task checkboxes natively in this document are mapped to ✅
- [x] `Docs/sprint2.md` status set to **Complete**

---
## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-06 | Product Owner | Initial Sprint 2 plan written and approved. |
