# API Contract — Launch Plan
## Styrvik Launch Control

Common conventions: see `API_Contract_Common.md`

---

## Endpoints

| Method | Path | Description |
|---|---|---|
| GET | `/api/plan/rows` | List all plan rows with dependencies and flags |
| POST | `/api/plan/rows` | Create a new plan row |
| GET | `/api/plan/rows/:id` | Get a single plan row |
| PUT | `/api/plan/rows/:id` | Update a plan row |
| DELETE | `/api/plan/rows/:id` | Delete a plan row |
| PATCH | `/api/plan/rows/sort` | Bulk-update sort order |
| POST | `/api/plan/rows/:id/dependencies` | Add a dependency to a plan row |
| DELETE | `/api/plan/rows/:id/dependencies/:predecessorId` | Remove a dependency |
| POST | `/api/plan/rows/:id/requirements` | Link a requirement to a plan row |
| DELETE | `/api/plan/rows/:id/requirements/:requirementId` | Remove a requirement link from a plan row |

---

## Path Resolution for `:id`

> All plan row routes that accept an `:id` path segment resolve the segment using the following rule:
>
> - If the segment matches UUID v4 format (`/^[0-9a-f-]{36}$/i`), it is treated as the internal UUID `plan_rows.id`.
> - If the segment does not match UUID v4 format, it is treated as a `user_key` and resolved to the internal UUID via a `WHERE user_key = $1` lookup.
> - If the `user_key` lookup finds no matching row, the server returns **404**.
> - This resolution is transparent to callers — all response bodies continue to return the full row object with both `id` (UUID) and `row_id` (integer) fields.
>
> Applies to: `GET /api/plan/rows/:id`, `PUT /api/plan/rows/:id`, `DELETE /api/plan/rows/:id`, and the successor `:id` on `POST /api/plan/rows/:id/dependencies`.

---

### GET /api/plan/rows
**Description:** List all plan rows with dependencies, linked requirement IDs, derived group fields, the CPM-computed `is_critical` flag, and the dependency-warning flag; ordered by `sort_order` within parent scope (top-level rows first, then children within their group, sorted by `sort_order`).
**Auth:** None (local only)
**Query params:**

| Param | Type | Required | Description |
|---|---|---|---|
| `status` | string | No | Filter by status value (e.g., `Not started`, `In progress`, `Done`, `Blocked`, `Not reached`, `Reached`) |
| `priority` | string | No | One of `High`, `Medium`, `Low`; applies to tasks only |
| `requirement_section` | string | No | Filter rows linked to at least one requirement in this section (exact section name) |

**Response 200:**
```json
[
  {
    "id": "uuid",
    "row_id": 7,
    "type": "task",
    "title": "Register with Brønnøysund",
    "parent_group_id": null,
    "sort_order": 3,
    "user_key": "register-company",
    "notes": null,
    "status": "Not started",
    "priority": "High",
    "start_date": "2026-04-01",
    "scheduling_mode": "duration",
    "duration": 5,
    "end_date": "2026-04-07",
    "milestone_date": null,
    "is_collapsed": false,
    "is_critical": true,
    "has_dependency_warning": true,
    "requirement_ids": ["LC-01"],
    "dependencies": [
      { "predecessor_id": "uuid", "predecessor_row_id": 5, "lag": 0 }
    ],
    "created_at": "2026-03-17T10:00:00Z",
    "updated_at": "2026-03-17T10:00:00Z"
  },
  {
    "id": "uuid",
    "row_id": 3,
    "type": "group",
    "title": "Phase 1 — Foundation",
    "parent_group_id": null,
    "sort_order": 1,
    "user_key": null,
    "notes": null,
    "is_collapsed": false,
    "is_critical": false,
    "has_dependency_warning": false,
    "requirement_ids": [],
    "dependencies": [],
    "derived_start_date": "2026-04-01",
    "derived_end_date": "2026-04-30",
    "derived_status": "Not started",
    "created_at": "2026-03-17T10:00:00Z",
    "updated_at": "2026-03-17T10:00:00Z"
  },
  {
    "id": "uuid",
    "row_id": 12,
    "type": "milestone",
    "title": "Company registered",
    "parent_group_id": "uuid",
    "sort_order": 2,
    "user_key": "company-registered",
    "notes": null,
    "status": "Not reached",
    "milestone_date": "2026-04-30",
    "is_critical": false,
    "has_dependency_warning": false,
    "requirement_ids": ["LC-01"],
    "dependencies": [],
    "created_at": "2026-03-17T10:00:00Z",
    "updated_at": "2026-03-17T10:00:00Z"
  }
]
```

**Field notes:**
- All response field names use snake_case.
- Fields not applicable to a row type are omitted or `null` (e.g., `milestone_date` is `null` for tasks; `start_date`, `end_date`, `duration`, `scheduling_mode`, `priority`, `status` are omitted for groups).
- Group rows include `derived_start_date`, `derived_end_date`, and `derived_status` computed from their direct children. These fields are absent on task and milestone rows.
- `has_dependency_warning` (boolean) — `true` when the row has at least one predecessor whose status is not `Done` (for tasks) or `Reached` (for milestones), accounting for lag: a predecessor is considered blocking only if it is not complete AND the lag-adjusted window has been reached (AC-03, AC-29). Always `false` for group rows.
- `is_critical` (boolean) — `true` when the row lies on the critical path of an existing dependency network (zero total float per CPM). This signal is only meaningful when at least one dependency exists in the plan. When no dependency network exists (i.e. no rows have any predecessors), `is_critical` is `false` for every row. Always `false` for group rows.
- `row_id` is the sequential integer display ID. `id` is the internal UUID.
- `user_key` (`string | null`) — optional human-readable stable identifier. Present on every row object; `null` when unset. When set, the value uniquely identifies the row and may be used in place of the UUID in `:id` path segments (see path resolution rule above).

**Errors:**
- `400` — Invalid filter param value.

---

### POST /api/plan/rows
**Description:** Create a new plan row. `row_id` is auto-assigned from the sequence and is never supplied by the caller. The accepted body fields and validation rules differ strictly by `type`. Providing a field that is not accepted for the given type returns 400 — groups must not receive scheduling or status fields; milestones must not receive duration or priority fields.
**Auth:** None (local only)

**Request body — type `task`:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `type` | string | Yes | Must be `"task"` |
| `title` | string | Yes | Max 500 chars, trimmed |
| `status` | string | No | One of `Not started`, `In progress`, `Done`, `Blocked`; defaults to `Not started` |
| `priority` | string | No | One of `High`, `Medium`, `Low` |
| `start_date` | string | No | ISO 8601 date (`YYYY-MM-DD`) |
| `scheduling_mode` | string | No | One of `duration`, `endDate`; defaults to `duration` when `start_date` and `duration` are supplied |
| `duration` | integer | No | Positive integer (working days); required when `scheduling_mode = "duration"` and `start_date` is provided |
| `end_date` | string | No | ISO 8601 date (`YYYY-MM-DD`); required when `scheduling_mode = "endDate"` and `start_date` is provided; derived and not accepted when `scheduling_mode = "duration"` |
| `parent_group_id` | string | No | UUID v4; must reference a `group`-type row; that group must have `parent_group_id = null` (no nested groups, AC-27) |
| `notes` | string | No | Max 5000 chars, trimmed |
| `user_key` | string | No | Slug matching `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`; max 100 chars; must be unique across all plan rows (non-null values only) |
| `requirement_ids` | string[] | No | Each element matches `/^[A-Z]{2,3}-\d{2,3}$/`; all must exist |

**Fields rejected for type `task`:** None — all fields above are the full accepted set.

**Request body — type `group`:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `type` | string | Yes | Must be `"group"` |
| `title` | string | Yes | Max 500 chars, trimmed |
| `notes` | string | No | Max 5000 chars, trimmed |
| `user_key` | string | No | Slug matching `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`; max 100 chars; must be unique across all plan rows (non-null values only) |

**Fields rejected for type `group` (AC-20):** `start_date`, `end_date`, `duration`, `scheduling_mode`, `status`, `priority`, `milestone_date`, `requirement_ids`, `depends_on`. Providing any of these returns `400` with message `"Field '{field}' is not accepted for row type 'group'"`.

**Request body — type `milestone`:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `type` | string | Yes | Must be `"milestone"` |
| `title` | string | Yes | Max 500 chars, trimmed |
| `milestone_date` | string | Conditional | ISO 8601 date (`YYYY-MM-DD`). Required when `dependencies` is absent or empty. May be null/omitted when `dependencies` is a non-empty array — the milestone is considered reached when its predecessor tasks complete. |
| `dependencies` | array | No | Array of predecessor objects (same shape as the body accepted by `POST /api/plan/rows/:id/dependencies`). Used only to determine the `milestone_date` conditionality rule during create; dependency records are inserted separately via `POST /api/plan/rows/:id/dependencies`. |
| `status` | string | No | One of `Not reached`, `Reached`; defaults to `Not reached` |
| `parent_group_id` | string | No | UUID v4; must reference a `group`-type row with `parent_group_id = null` |
| `notes` | string | No | Max 5000 chars, trimmed |
| `user_key` | string | No | Slug matching `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`; max 100 chars; must be unique across all plan rows (non-null values only) |
| `requirement_ids` | string[] | No | Each element matches requirement ID regex; all must exist |

**`milestone_date` conditionality rule (AC-23, S13-02):**
- `type === "milestone"` AND `milestone_date` is null/absent AND `dependencies` is absent or empty → **HTTP 400**, error: `"milestone_date is required when the milestone has no predecessors"`
- `type === "milestone"` AND `milestone_date` is null/absent AND `dependencies` is a non-empty array → **HTTP 201**, row accepted. The milestone is considered reached when its predecessor tasks complete.

**Fields rejected for type `milestone` (AC-23):** `start_date`, `end_date`, `duration`, `scheduling_mode`, `priority`. Providing any of these returns `400` with message `"Field '{field}' is not accepted for row type 'milestone'"`.

**`endDate` derivation on create (manual scheduling model — PRD §6.3.2):**
- For `type === "task"` with `scheduling_mode = "duration"`: the server derives and stores `end_date` as `start_date + duration` working days using the active working calendar (AC-30). The caller must not supply `end_date` when `scheduling_mode = "duration"`.
- For `type === "task"` with `scheduling_mode = "endDate"`: the caller supplies `end_date`; the server derives and stores `duration` as the working-day count between `start_date` and `end_date` (AC-31). The caller must not supply `duration` when `scheduling_mode = "endDate"`.
- `startDate` is always entered by Gabriel. The server never auto-moves `start_date` on create or update.
- The stored `end_date` value is returned as-is in all GET responses. It is never recomputed by the GET handler.

**Response 201:** The created plan row object (same shape as a list item in GET /api/plan/rows).

**Errors:**
- `400` — Validation failure (missing required field, invalid field value, field rejected for this row type).
- `400` — `user_key` does not match the slug pattern `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`. Error: `"user_key must match pattern ^[a-zA-Z0-9][a-zA-Z0-9-_]*$"`.
- `400` — `type === "milestone"` and `milestone_date` is null/absent and `dependencies` is absent or empty. Error: `"milestone_date is required when the milestone has no predecessors"`.
- `400` — `parent_group_id` references a non-group row or references a group that itself has a non-null `parent_group_id` (nested group forbidden, AC-27).
- `400` — `scheduling_mode = "duration"` but both `duration` and `end_date` are provided (ambiguous input).
- `404` — One or more `requirement_ids` do not exist.
- `404` — `parent_group_id` does not match any existing row.
- `409` — A plan row with the supplied `user_key` already exists. Error: `"user_key is already in use"`.

---

### GET /api/plan/rows/:id
**Description:** Get a single plan row with all fields, dependencies, and linked requirement IDs. `:id` is resolved as a UUID or `user_key` per the path resolution rule above.
**Auth:** None (local only)
**Request body / Query params:** None

**Response 200:** Single plan row object (same shape as a list item in GET /api/plan/rows).

**Errors:**
- `404` — Plan row not found.

---

### PUT /api/plan/rows/:id
**Description:** Update editable fields on a plan row. `:id` is resolved as a UUID or `user_key` per the path resolution rule above. The `type` field is immutable after creation (AC-36) — providing a `type` value that differs from the stored type returns 400. All provided fields are validated with the same rules as POST for the row's existing type. Fields that are not accepted for the row's type return 400 even on update. `user_key` may be updated to a new slug value, set to `null` to clear the key, or omitted entirely to leave it unchanged.
**Auth:** None (local only)
**Request body:** Any subset of the applicable POST body fields for the row's existing type, including `user_key`. `type` may be included only if it matches the stored value exactly; any different value is rejected.

**Scheduling recalculation on PUT (manual scheduling model — PRD §6.3.2):**
- If `scheduling_mode = "duration"` and both `start_date` and `duration` are provided in the body: server derives and stores `end_date` as `start_date + duration` working days using the active working calendar (AC-30). The caller must not supply `end_date` in this case.
- If `scheduling_mode = "endDate"` and both `start_date` and `end_date` are provided in the body: server derives and stores `duration` as the working-day count between `start_date` and `end_date` (AC-31). The caller must not supply `duration` in this case.
- If only `status`, `title`, `notes`, or other non-scheduling fields change: no `end_date` recalculation occurs. The stored `end_date` is returned unchanged.
- `startDate` is always entered by Gabriel. The server never auto-moves `start_date` in response to dependency changes or any other event.
- The stored `end_date` value is returned as-is in the response. It is never recomputed by the GET handler.

**`milestone_date` conditionality rule on PUT (AC-23, S13-02):**
- When updating a milestone row: if `milestone_date` is explicitly set to null/absent and the resulting row would have no predecessors (either the `dependencies` field in the body is empty/absent and the row currently has no stored dependencies), the server returns **HTTP 400**, error: `"milestone_date is required when the milestone has no predecessors"`.
- When updating a milestone row: if `milestone_date` is null/absent and the row has at least one predecessor (either supplied in the body or already stored in `plan_row_dependencies`), the update is accepted and `milestone_date` may be stored as null.

**Cascade scheduling on PUT (AC-AUTO-02, AC-AUTO-03 — Sprint 14):**
- On a successful 200 response, if the row's `end_date` (task) or `milestone_date` (milestone) changed as a result of the update, the server calls `cascadeSchedule` on this row immediately before returning the response.
- `cascadeSchedule` propagates the change transitively through the full successor chain: every direct and indirect successor has its `start_date` (and, where applicable, its `end_date` or `milestone_date`) recomputed using the cascade formula (see **Cascade Scheduling** section below).
- The cascade completes within the same request. The 200 response is returned only after all transitive successors have been updated in the database.
- If the update does not change `end_date` or `milestone_date`, no cascade is triggered.

**Response 200:** The updated plan row object (same shape as GET /api/plan/rows list item).

**Errors:**
- `400` — Validation failure (invalid field value, field rejected for this row type).
- `400` — `user_key` does not match the slug pattern `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`. Error: `"user_key must match pattern ^[a-zA-Z0-9][a-zA-Z0-9-_]*$"`.
- `400` — `type` field provided with a value different from the stored type (AC-36). Error message: `"Row type is immutable after creation"`.
- `400` — `parent_group_id` references a non-group row or a group that itself has a non-null `parent_group_id` (nested group forbidden, AC-27).
- `400` — `scheduling_mode = "duration"` but `end_date` is also provided (ambiguous; server cannot accept both).
- `404` — Plan row not found.
- `404` — `parent_group_id` does not match any existing row.
- `409` — The supplied `user_key` is already in use by another plan row. Error: `"user_key is already in use"`.

---

### DELETE /api/plan/rows/:id
**Description:** Delete a plan row. `:id` is resolved as a UUID or `user_key` per the path resolution rule above. If the row is a `group`, all direct children (tasks and milestones whose `parent_group_id` equals this group's UUID) have their `parent_group_id` set to `null` and are promoted to the top level before the group is deleted (AC-26). Both the child promotion and the group deletion occur within a single database transaction.
**Auth:** None (local only)
**Request body / Query params:** None

**Response 200:**
```json
{
  "deleted_id": "uuid",
  "promoted_children": ["uuid-1", "uuid-2"]
}
```
`promoted_children` is the array of UUIDs of rows that were promoted. It is an empty array `[]` if the deleted row was not a group or had no children.

**Errors:**
- `404` — Plan row not found.

---

## Launch Plan — Sort Order

### PATCH /api/plan/rows/sort
**Description:** Bulk-update the `sort_order` of plan rows by providing an explicit array of `{ id, sort_order }` pairs. Each pair sets the `sort_order` of the named row to the supplied value. All rows in the array are updated in a single database transaction. This endpoint supports drag-and-drop reordering in the Launch Plan list view.

> **Supersedes `PUT /api/plan/rows/sort`** (Sprint 18 PRE-02). The PUT endpoint used an implicit ordered-array approach; PATCH uses explicit sort values, which is required for partial reorders triggered by drag-and-drop. Implementations must use PATCH; the PUT route is retired.

**Auth:** None (local only)
**Request body:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `rows` | object[] | Yes | Non-empty array; each element must be a `{ id, sort_order }` object |
| `rows[].id` | string | Yes | UUID v4 matching an existing `plan_rows.id` |
| `rows[].sort_order` | integer | Yes | Non-negative integer |

**Request body example:**
```json
{
  "rows": [
    { "id": "uuid-a", "sort_order": 0 },
    { "id": "uuid-b", "sort_order": 1 },
    { "id": "uuid-c", "sort_order": 2 }
  ]
}
```

**Response 204:** No Content. Empty body.

**Errors:**
- `400` — Validation failure: `rows` is absent, empty, or contains an element with a missing/invalid `id` (not a UUID v4) or a missing/non-integer `sort_order`.
- `404` — One or more `id` values do not match any row in `plan_rows`.

---

## Launch Plan — Dependencies

### POST /api/plan/rows/:id/dependencies
**Description:** Add a finish-to-start dependency from a predecessor row to this row. The successor row (`:id`) is resolved as a UUID or `user_key` per the path resolution rule above. The predecessor is identified by its display integer `predecessor_row_id` or by its `predecessor_user_key`. Exactly one of `predecessor_row_id` or `predecessor_user_key` must be supplied — providing both returns 400. Returns 400 if the dependency would create a cycle.
**Auth:** None (local only)
**Request body:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `predecessor_row_id` | integer | Conditional | Positive integer matching an existing `row_id`. Required when `predecessor_user_key` is absent. Must not equal the `row_id` of the successor row itself (self-dependency is rejected). |
| `predecessor_user_key` | string | Conditional | Slug value matching an existing `plan_rows.user_key`. Required when `predecessor_row_id` is absent. Resolved to the internal UUID before storing. Must not resolve to the successor row itself (self-dependency is rejected). |
| `lag` | integer | No | Integer −365 to 365; defaults to 0 |

**Cascade scheduling on POST (AC-AUTO-01 — Sprint 14):**

On a successful 200 response, the server calls `cascadeSchedule` on the successor row (`:id`) immediately after the dependency record is inserted. The successor's `start_date` (task) or `milestone_date` (milestone) is derived as `shiftWorkingDays(predecessor.end_date, 1 + lag)`. If the successor has multiple predecessors, the latest derived date wins. The cascade propagates transitively through the full successor chain — every direct and indirect successor is updated in the same request before the response is returned.

See **Cascade Scheduling** below for the complete formula and `shiftWorkingDays` semantics.

- A dependency also produces a `has_dependency_warning = true` flag on `GET /api/plan/rows` if the predecessor is not yet complete and the lag-adjusted window has been reached (AC-29) — this is a read-time computed flag independent of stored dates.

**Response 200:**
```json
{
  "row_id": "uuid",
  "predecessor_id": "uuid",
  "predecessor_row_id": 5,
  "lag": 0
}
```
**Errors:**
- `400` — Validation failure, dependency would create a circular reference, or the predecessor resolves to the successor row itself (self-dependency). Error for self-dependency: `"A row cannot depend on itself"`.
- `400` — Both `predecessor_row_id` and `predecessor_user_key` are provided. Error: `"Provide either predecessor_row_id or predecessor_user_key, not both"`.
- `400` — Neither `predecessor_row_id` nor `predecessor_user_key` is provided. Error: `"Either predecessor_row_id or predecessor_user_key is required"`.
- `404` — Successor plan row not found, or predecessor not found (by `row_id` or `user_key`).
- `409` — Dependency already exists.

---

### DELETE /api/plan/rows/:id/dependencies/:predecessorId
**Description:** Remove a dependency. `:predecessorId` is the UUID of the predecessor row (not the display `rowId`).
**Auth:** None (local only)
**Request body / Query params:** None

**Response 200:**
```json
{ "row_id": "uuid", "predecessor_id": "uuid" }
```
**Errors:**
- `404` — Plan row not found, predecessor not found, or dependency link does not exist.

---

## Launch Plan — Requirement Links

### POST /api/plan/rows/:id/requirements
**Description:** Link a requirement to a plan row.
**Auth:** None (local only)
**Request body:**

| Field | Type | Required | Validation |
|---|---|---|---|
| `requirement_id` | string | Yes | Matches requirement ID regex |

**Response 201:**
```json
{ "plan_row_id": "uuid", "requirement_id": "LC-01" }
```
**Errors:**
- `400` — Validation failure.
- `404` — Plan row not found or requirement not found.
- `409` — This requirement is already linked to this plan row.

---

### DELETE /api/plan/rows/:id/requirements/:requirementId
**Description:** Remove the link between a plan row and a requirement. `:requirementId` is the requirement string ID (e.g. `LC-01`).
**Auth:** None (local only)
**Request body / Query params:** None

**Response 204:** No Content. Empty body.

**Errors:**
- `404` — Link not found (plan row does not exist, requirement does not exist, or the link between them does not exist).

---

## Cascade Scheduling

This section documents the server-side auto-scheduling behaviour introduced in Sprint 14. It applies to `POST /api/plan/rows/:id/dependencies` and `PUT /api/plan/rows/:id`.

### Core formula

```
successor.start_date = shiftWorkingDays(predecessor.end_date, 1 + lag)
```

For a successor with multiple predecessors, the formula is evaluated for each predecessor that has a date, and the latest (maximum) result is used. Predecessors with no `end_date` (task) or `milestone_date` (milestone) are skipped.

### `shiftWorkingDays` function

**Signature:** `shiftWorkingDays(baseDate: string, n: number, workWeek: WorkWeek, nonWorkingDates: string[]): string`

| Parameter | Type | Description |
|---|---|---|
| `baseDate` | `string` | ISO 8601 date (`YYYY-MM-DD`). The reference date the shift is measured from. |
| `n` | `number` | Number of working-day steps to shift. Zero, positive, or negative. |
| `workWeek` | `WorkWeek` | Active work-week pattern (which days of the week are working days). |
| `nonWorkingDates` | `string[]` | Array of ISO 8601 date strings for calendar exceptions (holidays, custom non-working days). |

**Semantics:**

| `n` value | Result |
|---|---|
| `n = 0` | Returns `baseDate` unchanged. |
| `n > 0` | Returns the nth working day strictly after `baseDate` (exclusive). Weekends and non-working dates are skipped. |
| `n < 0` | Returns the \|n\|th working day strictly before `baseDate` (exclusive). Used for lead/overlap. |

**Examples (Mon–Fri work week, no holidays):**

| `baseDate` | `n` | Result | Notes |
|---|---|---|---|
| `2026-04-03` (Friday) | `1` | `2026-04-06` (Monday) | Skips Saturday and Sunday |
| `2026-04-01` (Wednesday) | `1` | `2026-04-02` (Thursday) | Adjacent working day |
| `2026-04-03` (Friday) | `0` | `2026-04-03` (Friday) | Same day |
| `2026-04-06` (Monday) | `-1` | `2026-04-03` (Friday) | Previous working day, skips weekend |

**Lag support:** Lag values between −365 and 365 inclusive are accepted (validated by the dependencies endpoint). Positive lag adds extra working-day delay. Negative lag (lead) allows the successor to begin before the predecessor finishes.

### Cascade algorithm

The cascade traverses the successor graph starting from the changed row:

1. For the changed row, find all rows that declare it as a predecessor.
2. For each such successor, evaluate `shiftWorkingDays(predecessorEndDate, 1 + lag)` for every predecessor of that successor that has a date. Take the maximum result.
3. Update the successor's `start_date` (task) or `milestone_date` (milestone) in the database.
4. If the successor is a task with `scheduling_mode = "duration"` and `duration` is set, recompute `end_date = computeEndDate(start_date, duration)`.
5. Recurse into the successor's successors (step 1), using a visited set to guard against cycles.

The cascade completes synchronously within the originating request. A predecessor row with no `end_date` (task) or `milestone_date` (milestone) is skipped — its successors are not moved.

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-05 | Tech Lead | Extracted from `API_Contract.md` v2.2 as part of domain file split (S21-08). Content unchanged from source. Includes all plan rows, sort order, dependencies, requirement links, and cascade scheduling sections. |
