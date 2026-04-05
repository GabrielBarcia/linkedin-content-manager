# MCP Contract
## Styrvik Launch Control

| Field | Value |
|---|---|
| **Version** | 1.1 |
| **Date** | 2026-04-05 |
| **Status** | Approved |
| **Author** | Tech Lead |
| **Server name** | `styrvik-launch-control` |
| **Transport** | stdio |
| **SDK** | `@modelcontextprotocol/sdk` ^1.10.0 |
| **REST API contract** | `Docs/API_Contract.md` v2.2 |

---

## 1. Overview

The Styrvik MCP server exposes 14 tools that allow AI clients (Claude Code, other MCP-compatible agents) to manage the launch plan programmatically. It is a **thin HTTP proxy** — every tool call translates to one or more REST API requests. There is no direct database access and no business logic beyond what is described in this document.

**What this document covers:** MCP-specific contracts — tool names, input schemas, behaviour unique to the MCP layer, error conventions, and known limitations.

**What this document does not repeat:** Field-level validation rules, response body shapes, status codes, and business rules are already defined in `Docs/API_Contract.md`. Where a tool is a direct pass-through, this document references the relevant REST section rather than duplicating it.

---

## 2. Connection

### Registration

The server is registered in `.mcp.json` at the project root:

```json
{
  "mcpServers": {
    "styrvik": {
      "type": "stdio",
      "command": "npx",
      "args": ["tsx", "mcp/src/server.ts"],
      "cwd": "D:/AI Learning/VibeCoding/202603 Styrvik Launch Control App",
      "env": {
        "STYRVIK_API_URL": "http://localhost:4001"
      }
    }
  }
}
```

Claude Code reads `.mcp.json` at startup. After any change to this file, restart Claude Code to pick up the new configuration. Use `/mcp` to verify the `styrvik` server is listed as connected.

### Base URL

The server reads `process.env.STYRVIK_API_URL` at startup. If the variable is not set, it defaults to `http://localhost:4001`.

| Environment | URL |
|---|---|
| Dev (default) | `http://localhost:4001` |
| Prod | `http://localhost:4000` |

To target production from the MCP server, set `STYRVIK_API_URL=http://localhost:4000` in the `.mcp.json` `env` block or in the shell before starting Claude Code.

---

## 3. Shared Behaviour

These conventions apply to every tool.

### 3.1 Identifier resolution (`id` and `row_id` parameters)

Any parameter described as "UUID or `user_key`" is passed directly to the REST API path segment. The REST API applies the following resolution rule (documented in `API_Contract.md` §Launch Plan — Rows):

- If the segment matches UUID v4 format → treated as internal `plan_rows.id`
- Otherwise → treated as `user_key` and resolved via `WHERE user_key = $1`
- If neither matches → REST returns 404; MCP propagates this as `isError: true`

The MCP server does not perform its own lookup — it relies entirely on the REST layer.

### 3.2 Success response

Every tool returns a single MCP `ToolResult` with:

```
content: [{ type: "text", text: "<JSON string of REST response body>" }]
```

The JSON is pretty-printed with 2-space indentation.

### 3.3 Error response

Any REST response with HTTP status ≥ 400 is returned as:

```
content: [{ type: "text", text: "HTTP {status}: {JSON body}" }]
isError: true
```

The caller should read the `text` field for the error detail — it contains both the HTTP status code and the REST error body.

### 3.4 App unreachable (503)

If the REST API is not running or refuses the connection (`ECONNREFUSED` / `fetch failed`), the tool returns:

```
content: [{ type: "text", text: "HTTP 503: {\"error\": \"App not reachable at http://localhost:4001. Is the dev server running?\"}" }]
isError: true
```

This is never a network error thrown to the caller — it is always returned as a structured `isError` result.

### 3.5 Zod validation errors

If the tool input does not satisfy the Zod schema (wrong type, missing required field), Zod throws before any HTTP call is made:

```
content: [{ type: "text", text: "Error: {zod error message}" }]
isError: true
```

---

## 4. Tool Reference

| # | Tool | REST mapping | Required inputs |
|---|---|---|---|
| 1 | `plan_list_rows` | `GET /api/plan/rows` | — |
| 2 | `plan_get_row` | `GET /api/plan/rows/:id` | `id` |
| 3 | `plan_create_task` | `POST /api/plan/rows` (`type: task`) | `title` |
| 4 | `plan_create_group` | `POST /api/plan/rows` (`type: group`) | `title` |
| 5 | `plan_create_milestone` | `POST /api/plan/rows` (`type: milestone`) | `title` |
| 6 | `plan_update_row` | `PUT /api/plan/rows/:id` | `id` |
| 7 | `plan_delete_row` | `DELETE /api/plan/rows/:id` | `id` |
| 8 | `plan_add_dependency` | `POST /api/plan/rows/:id/dependencies` | `row_id` + one of `predecessor_row_id` / `predecessor_user_key` |
| 9 | `plan_remove_dependency` | `DELETE /api/plan/rows/:id/dependencies/:predId` | `row_id` + one of `predecessor_id` / `predecessor_user_key` |
| 10 | `plan_link_requirement` | `POST /api/plan/rows/:id/requirements` | `row_id`, `requirement_id` |
| 11 | `plan_unlink_requirement` | `DELETE /api/plan/rows/:id/requirements/:reqId` | `row_id`, `requirement_id` |
| 12 | `plan_bulk_create` | `POST /api/plan/rows` × N (sequential) | `rows` array |
| 13 | `readiness_overview` | `GET /api/readiness` | — |
| 14 | `requirements_list` | `GET /api/requirements` | — |

---

## 5. Tool Specifications

### plan_list_rows

Lists all plan rows. Delegates entirely to `GET /api/plan/rows` — see `API_Contract.md` §GET /api/plan/rows for response shape and field notes.

**Input schema:**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `status` | string | No | Filter by status. One of: `Not started`, `In progress`, `Done`, `Blocked`, `Not reached`, `Reached` |
| `priority` | string | No | Filter by priority. One of: `High`, `Medium`, `Low` |
| `requirement_section` | string | No | Filter rows linked to at least one requirement in this section (exact name) |

All parameters are optional. Omitting all returns every row.

---

### plan_get_row

Gets a single plan row by UUID or `user_key`. Delegates to `GET /api/plan/rows/:id`.

**Input schema:**

| Parameter | Type | Required | Description |
|---|---|---|---|
| `id` | string | Yes | UUID or `user_key` of the row |

**Errors:** 404 if the row does not exist.

---

### plan_create_task

Creates a task row. Delegates to `POST /api/plan/rows` with `type: "task"` injected by the server. See `API_Contract.md` §POST /api/plan/rows (type `task`) for full field documentation and validation rules.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `title` | string | Yes | Max 500 chars |
| `user_key` | string | No | Slug `^[a-zA-Z0-9][a-zA-Z0-9-_]*$`, max 100 chars, unique |
| `status` | string | No | One of: `Not started`, `In progress`, `Done`, `Blocked` |
| `priority` | string | No | One of: `High`, `Medium`, `Low` |
| `start_date` | string | No | ISO 8601 date `YYYY-MM-DD` |
| `scheduling_mode` | string | No | `duration` or `endDate` |
| `duration` | number | No | Positive integer (working days) |
| `end_date` | string | No | ISO 8601 date; only when `scheduling_mode: endDate` |
| `parent_group_id` | string | No | UUID of a top-level group row |
| `notes` | string | No | Max 5000 chars |
| `requirement_ids` | string[] | No | Each must reference an existing requirement |

**Errors:** 400 validation, 404 unknown `parent_group_id` or `requirement_ids`, 409 duplicate `user_key`.

---

### plan_create_group

Creates a group row. Delegates to `POST /api/plan/rows` with `type: "group"`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `title` | string | Yes | Max 500 chars |
| `user_key` | string | No | Slug format, unique |
| `notes` | string | No | Max 5000 chars |

Groups do not accept scheduling, status, priority, or requirement fields. Providing them returns 400.

---

### plan_create_milestone

Creates a milestone row. Delegates to `POST /api/plan/rows` with `type: "milestone"`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `title` | string | Yes | Max 500 chars |
| `user_key` | string | No | Slug format, unique |
| `milestone_date` | string | Conditional | Required when the milestone has no predecessors (AC-23) |
| `status` | string | No | `Not reached` or `Reached` |
| `parent_group_id` | string | No | UUID of a top-level group |
| `notes` | string | No | Max 5000 chars |
| `requirement_ids` | string[] | No | Each must reference an existing requirement |

**Important:** If `milestone_date` is omitted and no predecessors are added separately via `plan_add_dependency`, the REST API returns 400. To create a dependency-only milestone, create the milestone first with a temporary date, add the dependency, then clear the date via `plan_update_row`.

---

### plan_update_row

Updates one or more fields on an existing row. Delegates to `PUT /api/plan/rows/:id`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `id` | string | Yes | UUID or `user_key` of the row to update |
| `title` | string | No | |
| `user_key` | string \| null | No | Pass `null` to clear an existing key |
| `status` | string | No | |
| `priority` | string \| null | No | |
| `start_date` | string \| null | No | |
| `scheduling_mode` | string | No | |
| `duration` | number \| null | No | |
| `end_date` | string \| null | No | |
| `milestone_date` | string \| null | No | |
| `notes` | string \| null | No | |
| `is_collapsed` | boolean | No | |

Row type is immutable after creation — providing a different `type` returns 400. Scheduling cascade runs automatically on change to `start_date`, `duration`, or `end_date`.

**Errors:** 400 validation or type-rejected field, 404 row not found, 409 `user_key` conflict.

---

### plan_delete_row

Deletes a row. Delegates to `DELETE /api/plan/rows/:id`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `id` | string | Yes | UUID or `user_key` |

When a group row is deleted, all its direct children have `parent_group_id` set to `null` (promoted to top level). The response includes a `promoted_children` array of UUIDs.

---

### plan_add_dependency

Adds a finish-to-start dependency from a predecessor to a successor row. Delegates to `POST /api/plan/rows/:id/dependencies`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `row_id` | string | Yes | UUID or `user_key` of the **successor** (the row that depends on the predecessor) |
| `predecessor_row_id` | number | Conditional | Integer display `row_id`. Mutually exclusive with `predecessor_user_key`. |
| `predecessor_user_key` | string | Conditional | `user_key` of the predecessor row. Mutually exclusive with `predecessor_row_id`. |
| `lag` | number | No | Working days of lag (negative = lead). Range: −365 to 365. Default: 0. |

Exactly one of `predecessor_row_id` or `predecessor_user_key` must be provided. Providing both returns 400. Providing neither returns 400.

**Errors:** 400 mutual exclusion or self-reference or circular dependency, 404 row or predecessor not found, 409 dependency already exists.

---

### plan_remove_dependency

Removes an existing dependency. Delegates to `DELETE /api/plan/rows/:id/dependencies/:predecessorId`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `row_id` | string | Yes | UUID or user_key of the successor row |
| `predecessor_id` | string | Conditional | UUID of the predecessor row. Optional. Mutually exclusive with `predecessor_user_key`. |
| `predecessor_user_key` | string | Conditional | Optional. User-defined key of the predecessor row. Resolved to UUID via GET /api/plan/rows/:key. Mutually exclusive with `predecessor_id`. |

Exactly one of `predecessor_id` or `predecessor_user_key` must be provided. Providing both returns an error. Providing neither returns a Zod validation error.

When `predecessor_user_key` is provided, the MCP server performs a `GET /api/plan/rows/:predecessor_user_key` call to resolve the key to a UUID before issuing the DELETE. If the key does not resolve (404), the tool returns `isError: true` with a message identifying the unresolved key.

---

### plan_link_requirement

Links a requirement to a plan row. Idempotent. Delegates to `POST /api/plan/rows/:id/requirements`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `row_id` | string | Yes | UUID or `user_key` of the plan row |
| `requirement_id` | string | Yes | Requirement ID (e.g. `LC-01`) |

---

### plan_unlink_requirement

Removes the link between a requirement and a plan row. Delegates to `DELETE /api/plan/rows/:id/requirements/:requirementId`.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `row_id` | string | Yes | UUID or `user_key` of the plan row |
| `requirement_id` | string | Yes | Requirement ID (e.g. `LC-01`) |

---

### plan_bulk_create

Creates multiple plan rows in a single tool call. This tool handles the orchestration internally — the AI provides the full set of rows and the MCP server creates them in the correct order.

**This tool has MCP-specific logic that does not exist in the REST API.**

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `rows` | array | Yes | Array of row definitions (see below) |

Each element in `rows`:

| Field | Type | Required | Notes |
|---|---|---|---|
| `type` | string | Yes | `task`, `group`, or `milestone` |
| `title` | string | Yes | |
| `user_key` | string | No | Slug format. Used for dependency references within this batch. |
| `predecessor_user_keys` | string[] | No | `user_key` values of predecessors. May reference rows in this same batch or rows already in the plan. |
| `status` | string | No | |
| `priority` | string | No | |
| `start_date` | string | No | |
| `scheduling_mode` | string | No | |
| `duration` | number | No | |
| `end_date` | string | No | |
| `milestone_date` | string | No | |
| `parent_group_id` | string | No | UUID of a group row (must already exist) |
| `notes` | string | No | |
| `requirement_ids` | string[] | No | |

**Execution model:**

1. The server performs a **topological sort** (Kahn's algorithm) on the `rows` array using `predecessor_user_keys` as the dependency graph. Rows with no dependencies are sorted first.
2. If a circular dependency is detected among the batch, the tool returns `isError: true` immediately and **no rows are created**.
3. The server then creates rows sequentially in sorted order via `POST /api/plan/rows`.
4. After each row is created, its `user_key` → UUID mapping is recorded. Dependencies are added via `POST /api/plan/rows/:id/dependencies` using `predecessor_user_key`.
5. If individual row creation fails (e.g. 409 duplicate `user_key`), that row is skipped, its error is recorded, and the loop continues with the remaining rows.

**Success response:**

```json
{
  "created": 3,
  "rows": [
    { "user_key": "legal-setup", "id": "uuid-a", "row_id": 7 },
    { "user_key": "tax-reg", "id": "uuid-b", "row_id": 8 },
    { "user_key": "q1-milestone", "id": "uuid-c", "row_id": 9 }
  ],
  "errors": []
}
```

When `errors` is non-empty, `isError: true` is set. Rows that were created before the error remain in the plan — this is a partial success, not a rollback.

Anonymous rows (no `user_key`) are treated as isolated leaf nodes in the topological sort — they cannot be referenced as predecessors by other rows in the batch, but they are created without error.

---

### readiness_overview

Returns the readiness dashboard data. Delegates entirely to `GET /api/readiness`. See `API_Contract.md` §Readiness Dashboard for response shape.

**Input schema:** No parameters.

**Useful for:** Getting a high-level view of requirement coverage before deciding which plan rows to create or update.

---

### requirements_list

Lists all requirements. Delegates to `GET /api/requirements`. See `API_Contract.md` §GET /api/requirements for response shape.

**Input schema:**

| Parameter | Type | Required | Notes |
|---|---|---|---|
| `section` | string | No | Filter by exact section name |
| `priority` | string | No | One of: `P0`, `P1`, `P2` |
| `bucket` | string | No | One of: `Before first meeting`, `Before first invoice` |
| `effort` | string | No | One of: `Low`, `Medium`, `High` |

**Useful for:** Looking up requirement IDs before linking them to plan rows.

---

## 6. Server internals reference

This section is for developers maintaining `mcp/src/server.ts`.

### File structure

| File | Purpose |
|---|---|
| `mcp/src/server.ts` | Entry point. Registers all tools. Handles `CallToolRequestSchema` dispatch. |
| `mcp/src/utils.ts` | Pure functions: `buildQuery` (query string builder) and `topoSort` (Kahn's algorithm). Both are unit-tested independently. |
| `mcp/src/__tests__/server.test.ts` | Unit tests for `buildQuery` and `topoSort`. Does not start the server or make HTTP calls. |

### Build and run

```bash
# Dev (no build step):
cd mcp && npx tsx src/server.ts

# Production build:
cd mcp && npm run build   # outputs to mcp/dist/

# Run built output:
node mcp/dist/server.js
```

`mcp/dist/` and `mcp/node_modules/` are excluded from git (`.gitignore`).

### TypeScript

`mcp/tsconfig.json` targets ES2022 with `NodeNext` module resolution. SDK imports use `.js` extensions in source (required for ESM interop with the MCP SDK).

---

## 7. Known limitations and deferred items

| ID | Priority | Description | Workaround |
|---|---|---|---|
| — | — | No known limitations. | — |

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-04 | Tech Lead | Initial document. Covers all 14 tools from Sprint 20. References API_Contract.md v2.2. |
| v1.1 | 2026-04-05 | Full-Stack Developer | Sprint 21 (S21-06): `plan_remove_dependency` — added `predecessor_user_key` optional parameter; `predecessor_id` is now optional and mutually exclusive with `predecessor_user_key`. Updated §4 tool reference table and §7 Known Limitations (inline spec note removed; limitation resolved). |
| v1.2 | 2026-04-05 | Claude Code | Sprint 21 (S21-03): BUG-S20-01 resolved — removed limitation entry from §7 and inline note from `plan_bulk_create` section; updated anonymous row behaviour description. |
