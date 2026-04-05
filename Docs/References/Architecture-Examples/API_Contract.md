# API Contract — Index
## Styrvik Launch Control

This is the index for the REST API contracts of the Styrvik Launch Control app. All endpoint definitions live in domain-specific files. Load only the file(s) relevant to the work being done.

---

## Domain Files

| File | Endpoints Covered |
|---|---|
| [`API_Contract_Common.md`](API_Contract_Common.md) | Shared conventions: base URL, auth, error format, date format, pagination, ID types, path resolution |
| [`API_Contract_Requirements.md`](API_Contract_Requirements.md) | `GET/POST /api/requirements`, `GET/PUT/DELETE /api/requirements/:id` |
| [`API_Contract_Solutions.md`](API_Contract_Solutions.md) | `GET/POST /api/solutions`, `GET/PUT/DELETE /api/solutions/:id`, `/api/solutions/:id/requirements`, `PUT /api/solutions/:id/scores` |
| [`API_Contract_Criteria.md`](API_Contract_Criteria.md) | `GET/POST /api/criteria`, `PUT/DELETE /api/criteria/:id` |
| [`API_Contract_Plan.md`](API_Contract_Plan.md) | All `/api/plan/rows` endpoints: CRUD, sort, dependencies, requirement links, cascade scheduling |
| [`API_Contract_Readiness.md`](API_Contract_Readiness.md) | `GET /api/readiness` |
| [`API_Contract_Coverage.md`](API_Contract_Coverage.md) | `GET /api/coverage` |
| [`API_Contract_Calendar.md`](API_Contract_Calendar.md) | `GET /api/calendar`, `PUT /api/calendar/workweek`, `POST/DELETE /api/calendar/non-working-dates` |
| [`API_Contract_Export.md`](API_Contract_Export.md) | `GET /api/export`, `POST /api/import` |
| [`API_Contract_Snapshots.md`](API_Contract_Snapshots.md) | `GET/POST /api/snapshots`, `GET/DELETE /api/snapshots/:id`, `POST /api/snapshots/:id/restore` |

---

## Agent Loading Guide

Load only the files relevant to the task at hand:

| Task | Files to load |
|---|---|
| Plan feature work | `API_Contract_Plan.md` + `API_Contract_Common.md` |
| Requirements feature work | `API_Contract_Requirements.md` + `API_Contract_Common.md` |
| Solutions / evaluation feature work | `API_Contract_Solutions.md` + `API_Contract_Criteria.md` + `API_Contract_Common.md` |
| Readiness or coverage feature work | `API_Contract_Readiness.md` + `API_Contract_Coverage.md` + `API_Contract_Common.md` |
| Calendar feature work | `API_Contract_Calendar.md` + `API_Contract_Common.md` |
| Export / import feature work | `API_Contract_Export.md` + `API_Contract_Common.md` |
| Snapshot / rollback feature work | `API_Contract_Snapshots.md` + `API_Contract_Common.md` |
| Cross-domain work | Load the relevant domain files + `API_Contract_Common.md` |
| Full system review | Load all domain files |

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-03 | Tech Lead | Original monolithic API contract (v2.2). |
| v2.0 | 2026-04-05 | Tech Lead | Replaced endpoint content with this one-page index. All endpoint definitions moved to 9 domain files (S21-08). Full version history preserved in each domain file's Document Control table. |
| v2.1 | 2026-04-05 | Tech Lead | Added API_Contract_Snapshots.md domain file for Sprint 22 snapshot feature. |
