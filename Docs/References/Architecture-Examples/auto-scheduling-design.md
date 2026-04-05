# Auto-Scheduling Design
## Styrvik Launch Control

| Field | Value |
|---|---|
| **Date** | 2026-03-23 |
| **Author** | Claude Code |
| **Status** | Approved |
| **Driven by** | Bugs_User_Reported.md items 2 and 3 |

---

## Problem

The current system uses manual scheduling: Gabriel must enter `start_date` for every task by hand. When a dependency is set, the successor's start date does not move. When a predecessor's duration changes, nothing cascades. This makes the plan static and forces Gabriel to manually re-enter dates whenever any predecessor changes.

---

## Design

### Reference model

MS Project / ProjectLibre Finish-to-Start (FS) auto-scheduling. This is the accepted standard for this feature.

### Core formula

```
successor.start_date = addWorkingDays(predecessor.end_date, 1 + lag)
```

- `lag = 0` → successor starts the next working day after predecessor ends (MS Project default)
- `lag > 0` → additional waiting days (delay)
- `lag < 0` → lead time (overlap); successor can start before predecessor finishes

For a successor with **multiple predecessors**, take the maximum result across all predecessors that have a date. Predecessors with no date are skipped.

### Date source per row type

| Row type | "End date" used as cascade source |
|---|---|
| Task | `end_date` |
| Milestone | `milestone_date` |

Both task and milestone successors follow the same cascade rule.

### What gets updated on cascade

For a **task** successor:
1. Set `start_date = addWorkingDays(max_predecessor_date, 1 + lag)`
2. If `duration` is set: recompute `end_date = computeEndDate(start_date, duration)`
3. If `scheduling_mode = endDate` and `end_date` is stored: recompute `duration = computeDuration(start_date, end_date)`

For a **milestone** successor:
1. Set `milestone_date = addWorkingDays(max_predecessor_date, 1 + lag)`

### Cascade triggers

| Event | Trigger condition |
|---|---|
| `PUT /api/plan/rows/:id` | Row's effective date changed (`end_date` for tasks, `milestone_date` for milestones) |
| `POST /api/plan/rows/:id/dependencies` | Always (new dependency just linked) |

### Cascade algorithm

```
function cascade(changedRowId, visitedSet):
  if changedRowId in visitedSet: return   // cycle guard
  visitedSet.add(changedRowId)

  successors = rows that have changedRowId as a predecessor
  for each successor:
    predecessorDates = []
    for each of successor's predecessors:
      effectiveDate = predecessor.end_date OR predecessor.milestone_date
      if effectiveDate is not null:
        predecessorDates.push(addWorkingDays(effectiveDate, 1 + predecessor.lag))

    if predecessorDates is empty: continue  // no dates to drive from
    newStartOrDate = max(predecessorDates)

    update successor in DB
    cascade(successor.id, visitedSet)  // recurse
```

The visited set protects against any residual cycle edge cases even though the dependency creation endpoint already blocks circular references.

### What does NOT change

- Gabriel can still manually type a `start_date` in the form. The next cascade from a predecessor will overwrite it — this is the expected behaviour for a dependency-driven plan, consistent with MS Project's auto-scheduling mode.
- No new API endpoints. No new UI components.
- No change to how dependencies are created or displayed.

---

## Out of scope (for now)

| Feature | Notes |
|---|---|
| SS / FF / SF dependency types | FS only; can be added later |
| Per-task manual/auto mode toggle | All tasks with predecessors are auto-scheduled |
| Date constraints (must start on, must finish by) | Not supported |
| Resource levelling | Not supported |

---

## Impact on existing code

| File | Change |
|---|---|
| `app/src/services/scheduling.ts` | Verify `addWorkingDays` handles negative input; add if needed |
| `app/src/app/api/plan/rows/[id]/route.ts` | Add cascade call after PUT |
| `app/src/app/api/plan/rows/[id]/dependencies/route.ts` | Add cascade call after POST |
| DB / validation | Verify lag column allows negative integers |

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-23 | Claude Code | Initial design. Approved by Gabriel. |
