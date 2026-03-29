---
name: preparing-sprint
description: Prepares the next sprint for the [Project Name] — covers the full planning lifecycle from reading previous sprint state through producing an approved sprint plan document ready for execution. Use this skill whenever the user says "prepare next sprint", "plan sprint", "plan the next sprint", "let's plan sprint N", "start sprint planning", or any variation of wanting to scope or prepare the upcoming sprint. The skill drives a product-owner agent to write the plan, a principal-architect agent to resolve design dependencies, and gets everything approved before handing off to executing-sprint.
---

# Preparing a Sprint

This skill produces a single approved artifact: **`Docs/sprint{N}.md`** — a complete, agent-ready sprint plan that can be handed directly to `executing-sprint`.

---

## Step 1 — Determine Sprint Number

Read the following documents to establish context:
- `Docs/Sprint_Plan.md` — master plan showing all sprints S0–S12
- The most recent `Docs/sprint{N}.md` file (e.g., `sprint3.md`) — to find the last completed sprint
- `Docs/sprint{N}_qa_review.md` — final QA test status for the last sprint
- `Docs/sprint{N}_bug_report.md` — any open bugs to carry forward

The next sprint number is the last completed sprint + 1.

---

## Step 1a — Push to GitHub (Sprint Approval Signal)

Running `preparing-sprint` means Gabriel has approved the previous sprint. Push the local commit to GitHub now:

```bash
git push origin main
```

If the push fails (e.g. remote has diverged), report the error to Gabriel and do not proceed until resolved.

---

## Step 1b — Archive Previous Sprint Docs and Execution Plans

**CRITICAL:** After determining N, archive the PREVIOUS sprint (sprint{N-1}) documents and execution plans. Archiving happens when preparing the next sprint, after user acceptance is complete (see `Docs/DOCUMENT_TAXONOMY.md` for rationale).

**Files to archive:**

1. **Previous sprint documents** → `Docs/Archive/sprints/`
   - `Docs/sprint{N-1}.md`
   - `Docs/sprint{N-1}_qa_review.md`
   - `Docs/sprint{N-1}_bug_report.md`

2. **Execution plans from previous sprint** → `Docs/Archive/plans/`
   - All `*.md` files in `Docs/plans/` (if any exist)
   - These are step-by-step implementation plans created during sprint {N-1}

3. **Any older sprint docs still in root** → `Docs/Archive/sprints/`
   - `Docs/sprint{N-2}.md`, `Docs/sprint{N-2}_qa_review.md`, etc.
   - Any sprint files older than {N-1}

Use `mv` via Bash. Create `Docs/Archive/sprints/` and `Docs/Archive/plans/` directories if they don't exist.

**Example:** When preparing sprint 11:
- Archive sprint 10 docs → `Archive/sprints/`
- Archive any plans in `Docs/plans/` → `Archive/plans/`
- Archive any older sprints still in root

---

## Step 2 — Spawn the Product Owner Agent

Spawn a **product-owner** agent with this context:
- `Docs/PRD.md` — full product specification and acceptance criteria
- `Docs/Sprint_Plan.md` — master sprint plan (what's scheduled for this sprint)
- `Docs/Archive/sprints/sprint{N-1}.md` — previous sprint document (deferred items, carry-forwards) — **Note:** This was archived in Step 1b, so read from Archive
- `Docs/Archive/sprints/sprint{N-1}_qa_review.md` — previous sprint QA closure report
- `Docs/Archive/sprints/sprint{N-1}_bug_report.md` — open bugs and gaps
- `Docs/Design/UX/User_Stories.md` — user stories for scope confirmation
- `Docs/tasks.md` — any alignment or pre-sprint tasks

**Task for the product-owner agent:** Write `Docs/sprint{N}.md` following the standard format defined in `references/sprint-document-template.md`. The document must include:
1. Sprint metadata table
2. Sprint goal (one clear sentence)
3. Carry-forwards from the previous sprint (deferred P1s, open gaps)
4. Pre-sprint prerequisites — list any Principal Architect tasks needed before development can start (new API endpoints, DB schema changes, architecture decisions). If none are needed, state explicitly "No pre-sprint prerequisites."
5. Feature work sections broken down by layer/area
6. Master task list with all tasks assigned to the correct agent
7. Definition of Done

Set the document status to **Draft**.

---

## Step 3 — Spawn the Principal Architect Agent (if prerequisites exist)

If the sprint plan contains pre-sprint prerequisites (Principal Architect tasks), spawn a **principal-architect** agent with:
- The draft `Docs/sprint{N}.md`
- `Docs/PRD.md`
- `Docs/API_Contract.md`
- `Docs/Solution_Architecture.md`
- `Docs/schema.sql`

**Task for the principal-architect agent:** Complete each pre-sprint prerequisite task listed in the draft sprint plan:
- Update `Docs/API_Contract.md` with any new endpoints required
- Update `Docs/schema.sql` with any new tables or columns required
- Create design documents in `Docs/Design/Technical/` or `Docs/Design/Product/` if architectural decisions are made
- Record decisions and rationale in the sprint document's prerequisites section
- Mark each prerequisite as ✅ complete with notes

If no prerequisites exist, skip this step.

---

## Step 4 — Product Owner Approves

After the Principal Architect completes prerequisites, spawn a **product-owner** agent to:
1. Review the Principal Architect's outputs (updated API_Contract.md, schema.sql)
2. Confirm the sprint plan is complete and feasible
3. Update `Docs/sprint{N}.md` status from **Draft** to **Approved**
4. Record the input documents used (versioned list in the header table)

Present the final `Docs/sprint{N}.md` to the user for review.

---

## Step 5 — Present to User

Tell the user:

> "Sprint {N} plan is ready for your review at `Docs/sprint{N}.md`. Once you approve, run `executing-sprint` to begin implementation."

Do not begin execution. The user must explicitly ask to execute the sprint.

---

## Document Naming Convention

| Document | File Name |
|---|---|
| Sprint plan | `Docs/sprint{N}.md` |
| QA Review Log | `Docs/sprint{N}_qa_review.md` |
| Bug Report | `Docs/sprint{N}_bug_report.md` |

Use zero-padded sprint numbers only if the master plan uses them. Otherwise use plain numbers: `sprint4.md`, not `sprint04.md`.

---

## Reference

The standard document formats are in `references/sprint-document-template.md`. Pass this file to agents that need to create or update sprint documents.
