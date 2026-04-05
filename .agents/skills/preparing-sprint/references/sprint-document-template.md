# Sprint Document Template

Use this template for all `Docs/sprint{N}.md` files. Do not deviate from the structure — the executing-sprint skill parses this format.

---

```markdown
# Sprint {N} — {Sprint Name}
## [Project Name]

| Field | Value |
|---|---|
| **Sprint** | S{N} |
| **Date** | YYYY-MM-DD |
| **Status** | Draft \| Approved \| In Progress \| Complete |
| **Author** | Product Owner |
| **Input documents** | PRD v{X}, QA_Review_Log_S{N-1} v{X}, Bug_Reports_S{N-1} v{X}, User_Stories v{X}, sprint{N-1}.md |

---

## Sprint Goal

{One clear sentence: what Gabriel can do when this sprint is done that he couldn't do before.}

---

## Carry-Forwards from Sprint {N-1}

{List any deferred P1/P2 items, open gaps, or unresolved bugs brought forward from the previous sprint. If none, state: "No carry-forwards."}

| ID | Priority | Description | Original Sprint | Notes |
|---|---|---|---|---|

---

## Pre-Sprint Prerequisites

{List all Tech Lead tasks that must be completed BEFORE development begins. These block the Full-Stack Developer from starting. If none, state: "No pre-sprint prerequisites."}

| ID | Owner | Task | Status | Notes |
|---|---|---|---|---|
| PRE-01 | Tech Lead | {Task description} | ⬜ / ✅ | {Notes} |

---

## {Feature/Layer Section Name}

{One paragraph summarising what is being built and why it matters for Gabriel.}

### {Subsection — e.g., API (TDD)}

{Brief note on file locations, test co-location, etc.}

| Task | Status | Notes |
|---|---|---|
| **RED** — Write failing tests for {endpoint/feature} | ⬜ | |
| **GREEN** — Implement {endpoint/feature} | ⬜ | |
| All tests pass | ⬜ | |

### {Subsection — e.g., UI}

| Task | Status | Notes |
|---|---|---|
| {Component/page name} | ⬜ | |

---

## Master Task List

| ID | Priority | Agent | Description | Status | Notes |
|---|---|---|---|---|---|
| S{N}-01 | P0 \| P1 \| P2 | Tech Lead \| Full-Stack Dev \| QA Engineer | {Description} | ⬜ | |

**Priority guide:**
- **P0** — Must deliver this sprint. Sprint does not close without these.
- **P1** — Deliver if P0 complete with capacity remaining.
- **P2** — Explicitly deferred to Sprint {N+1}.

---

## Definition of Done

- [ ] All P0 tasks complete
- [ ] `npx vitest run` inside `app/` → 0 failures, 0 skipped
- [ ] QA Engineer recommends sprint closure in `sprint{N}_qa_review.md`
- [ ] `Docs/sprint{N}_qa_review.md` written and complete
- [ ] `Docs/sprint{N}_bug_report.md` written — no open P0 bugs
- [ ] All deferred P1/P2 items listed in the next sprint's carry-forwards
- [ ] Product Owner has verified all individual sub-task checkboxes natively in this document are mapped to ✅
- [ ] `Docs/sprint{N}.md` status set to **Complete**
```

---

## QA Review Log Template

Use this for `Docs/sprint{N}_qa_review.md`:

```markdown
# QA Review Log — Sprint {N}
## [Project Name]

| Field | Value |
|---|---|
| **Sprint** | S{N} |
| **Date** | YYYY-MM-DD |
| **QA Engineer** | QA Agent |
| **Scope** | {Brief description of what was tested} |
| **Test run command** | `npx vitest run --reporter=verbose` inside `app/` |
| **Test run result** | {X} test files, {X} tests, {X} passing, {X} failing, {X} skipped |
| **Decision** | PASS \| CONDITIONAL PASS \| FAIL |

---

## 1. Sprint {N} Scope

{List what was delivered this sprint and what was tested.}

---

## 2. Test Results

### 2.1 Test Suite Summary

| Area | Tests | Pass | Fail | Skip |
|---|---|---|---|---|
| {API area} | {X} | {X} | {X} | {X} |

### 2.2 New Tests Added This Sprint

| File | Tests | Notes |
|---|---|---|
| `{test file path}` | {X} | {Notes} |

---

## 3. Quality Assurance

### 3.1 Independent Tests Added

*(QA completes)*

| Test file | Tests added | What they cover |
|---|---|---|
| `{path}` | {X} | {e.g., empty state — no requirements in DB} |

Tests before QA: {X}. Tests after QA: {X}. Net new: {X}.

### 3.2 Acceptance Criteria Coverage

*(QA completes)*

| AC | Description | Status | Test file |
|---|---|---|---|
| AC-{XX} | {Description} | ✅ Covered \| ⚠️ Partial \| ❌ Not covered | `{path}` |

### 3.3 Design Fidelity Audit

*(QA completes — when approved design artifacts exist for this sprint's UI changes)*

| Component/Page | Design artifact | Deviations found | Bugs logged |
|---|---|---|---|
| {e.g., Readiness page} | `Docs/Design/Visual/redesign_Readiness_v1.html` | {e.g., KPI ring card missing progress bar} | BUG-S{N}-01 |

If no approved design artifacts exist for this sprint's UI changes: "No approved design artifacts — design fidelity audit not applicable."
If no UI changes: "No UI changes this sprint — design fidelity audit not required."

### 3.4 Exploratory Testing

*(QA completes)*

Journeys tested:
- {e.g., Create requirement → link solution → verify coverage page updates}
- {e.g., Empty state: no plan rows → verify empty state message renders}
- {e.g., Error state: submit form with missing required field → verify validation message}

Findings: {List any unexpected behavior found, or "No issues found during exploratory testing."}

### 3.5 Build Verification

*(QA completes — UI sprints only)*

- `npm run build`: {PASS / FAIL — output}
- `npx tsc --noEmit`: {PASS / CONDITIONAL PASS / FAIL — note any pre-existing errors vs. new errors}

If no UI changes: "No UI changes this sprint — build verification not required."

### 3.6 Final Rendering Check

*(Gabriel completes — last step before sprint approval)*

> These items cannot be verified from code alone. Run `npm run dev` inside `app/` and open http://localhost:3000. Mark each Pass or Fail.

| Component / Page | What to verify | Result |
|---|---|---|
| {e.g., KPI ring cards} | {e.g., SVG ring fills proportionally — not a flat bar or zero-width} | ☐ Pass ☐ Fail |

*Target: 5 items or fewer. If any item fails, report it — QA will continue the bug loop before recommending final closure.*

If no UI changes: "No UI changes this sprint — rendering check not required."

---

## 4. Gaps and Issues

### 4.1 Open Bugs (carry to Bug_Reports_S{N}.md)

{List any bugs found. If none: "No bugs found."}

### 4.2 Test Gaps

{List any gaps in coverage. If none: "No test gaps."}

---

## 5. QA Recommendation

**CLOSE SPRINT** — All P0 acceptance criteria verified. Test suite passing. No UI changes (or build verification passed).

OR

**CLOSE SPRINT — pending Gabriel's final rendering check (Section 3.6).**

OR

**HOLD — bugs to fix:**
- {BUG-XX}: {brief description} (P0/P1)

Deferred to Sprint {N+1}: {list of P2 items}
```

---

## Bug Report Template

Use this for `Docs/sprint{N}_bug_report.md`:

```markdown
# Bug Reports — Sprint {N}
## [Project Name]

---

## BUG-{XX}

| Field | Value |
|---|---|
| **ID** | BUG-{XX} |
| **Sprint** | S{N} |
| **Severity** | P0 \| P1 \| P2 |
| **Status** | Open \| In Progress \| Resolved — YYYY-MM-DD |
| **Component** | `{file path}` — {function/handler} |
| **Discovered by** | Automated test \| Manual inspection \| QA review |
| **Confirmed via** | {How it was confirmed} |
| **AC** | AC-{XX} |

### Description

{Clear, concise description of the bug.}

### Steps to Reproduce

1. {Step}
2. {Step}

### Expected Behavior

{What should happen.}

### Actual Behavior

{What actually happens, including error messages.}

### Root Cause

{Root cause analysis — must be identified before fix begins.}

### Fix Applied

{Description of fix once resolved. Leave blank if open.}
```
