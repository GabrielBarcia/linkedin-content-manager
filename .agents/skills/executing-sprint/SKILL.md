---
name: executing-sprint
description: Executes an approved sprint for the [Project Name] — spawns subagents for each task in plan order, runs Dev/QA cycles, drives bug fixing until QA recommends closure, then closes the sprint. Use this skill whenever the user says "execute next sprint", "start the sprint", "begin sprint", "let's execute sprint N", "run the sprint", or any variation of starting actual implementation work on an approved sprint plan. Requires an approved sprintN.md to exist. Do NOT use this for planning — use preparing-sprint for that.
---

# Executing a Sprint

This skill drives a sprint from approved plan to closed sprint. It spawns the right agents in the right order, manages the bug loop, and produces a complete closure record.

**Requires:** An approved `Docs/sprint{N}.md` with status **Approved**.

---

## Step 1 — Read the Sprint Plan

Read `Docs/sprint{N}.md` to determine:
- Sprint number N
- All tasks in the Master Task List (ID, Priority, Agent, Description)
- Pre-sprint prerequisites (Tech Lead tasks) — these must be ✅ before dev starts
- Definition of Done criteria

Also read:
- `Docs/PRD.md` — acceptance criteria reference
- `Docs/API_Contract.md` — current API contracts
- `Docs/Solution_Architecture.md` — architecture constraints
- `Docs/schema.sql` — current DB schema
- Previous sprint's QA review and bug report — for context on what was deferred

Create the per-sprint output documents immediately:
- `Docs/sprint{N}_qa_review.md` — initialize with header, leave body blank
- `Docs/sprint{N}_bug_report.md` — initialize with header, leave body blank

Document templates are in `.agents/skills/preparing-sprint/references/sprint-document-template.md`.

---

## Step 2 — Execute Principal Architect Tasks

If the sprint has pre-sprint prerequisite tasks (PRE-XX) that are not yet ✅:

Spawn a **principal-architect** agent with the relevant documents and task list. The principal-architect:
- Updates `Docs/API_Contract.md` with new endpoints
- Updates `Docs/schema.sql` with new tables/columns
- Records all decisions in the sprint plan's prerequisites section

When the principal-architect agent completes, update each PRE-XX task to ✅ in `Docs/sprint{N}.md`.

Wait for all Principal Architect tasks to be complete before proceeding to development.

---

## Step 3 — Execute Development Tasks

Work through the Master Task List in priority order: **P0 first, then P1**.

### Task ordering rules

1. Execute tasks **one at a time**, in order. Wait for each agent to complete and mark the task ✅ before starting the next.
2. Never start a P1 task while any P0 task is incomplete.
3. Do **not** use `dispatching-parallel-agents` or run background agents during sprint execution. Sequential execution is intentional: if the session runs out of tokens, the last ✅ in `Docs/sprint{N}.md` tells you exactly where to resume.

### If the session runs out of tokens mid-sprint

When you start a new session after a context cutoff:

1. Read `Docs/sprint{N}.md` — find the Master Task List and identify the last task marked ✅.
2. Read `Docs/sprint{N}_bug_report.md` — check for any open bugs that need fixing before moving forward.
3. Read `Docs/sprint{N}_qa_review.md` — check the current QA recommendation.
4. Resume from the **next incomplete task** (⬜) in priority order.
5. Do not re-run tasks that are already ✅ unless a subsequent bug report explicitly invalidates their work.

### For each Full-Stack Developer task

Spawn a **full-stack-developer** agent with:
- The specific task description from `Docs/sprint{N}.md`
- `Docs/API_Contract.md` — API contract to implement against
- `Docs/Solution_Architecture.md` — folder structure, layering rules
- `Docs/Design_System.md` — CSS tokens and component patterns
- `Docs/schema.sql` — current DB schema
- `Docs/PRD.md` — acceptance criteria for the feature being built

**TDD is mandatory.** Every Full-Stack Developer task follows RED → GREEN order:
1. Write failing tests first (RED)
2. Implement until tests pass (GREEN)
3. Run `npx vitest run` — confirm 0 failures before marking task done

Mark each task ✅ in `Docs/sprint{N}.md` as it completes.

### For each task, perform Code Review & Static Analysis (Quality Gate 5)

Immediately after the Full-Stack Developer finishes a task, you MUST spawn the **principal-architect** agent to review the code. The QA Engineer cannot be spawned until this gate passes.
- Spawn the **principal-architect** to review the new code against architecture, performance, and best practices.
- If the Architect REJECTS the code (FAILS QG5):
  - The Architect will log the rejection bugs in `Docs/sprint{N}_qa_review.md` under a `PA` prefix.
  - Route the task back to the **full-stack-developer** to fix.
- If the Architect APPROVES the code (PASSES QG5):
  - You may proceed to spawn the QA Engineer.

### For each QA Engineer task

QA is a quality gate, not a test re-runner. The developer proved their implementation works. QA's job is to find what the developer didn't cover, verify design intent was preserved, and ensure Gabriel receives a certified build — not a list of things to check himself.

Spawn a **qa-engineer** agent with:
- The specific task description
- The implementation files produced by the Full-Stack Developer
- `Docs/PRD.md` — acceptance criteria to verify against
- `Docs/sprint{N}.md` — sprint plan with all AC listed
- `Docs/sprint{N}_qa_review.md` — to append results and findings
- `Docs/sprint{N}_bug_report.md` — to log any bugs found
- Any approved design artifacts for changed areas (HTML prototypes, spec documents in `Docs/Design/Visual/` or `Docs/Design/UX/`)

The QA Engineer works through five steps in order:

#### Step QA-1: Independent test coverage

Write tests the developer did not write. The developer wrote tests to prove their implementation works. QA writes tests to try to break it:
- **Empty states** — what renders when there is no data? Is it the correct empty state message and action?
- **Error states** — invalid input, missing required fields, API failures. Are errors surfaced correctly?
- **Boundary values** — maximum-length strings, zero counts, negative numbers, special characters
- **Cross-page consistency** — a value set on one page appears correctly on another page

Report the net-new test count: how many tests existed before QA, how many after.

#### Step QA-2: Acceptance criteria verification

Walk through every AC line in `Docs/sprint{N}.md`. For each AC:
- If a developer test already covers it: confirm and cite the test file and test name
- If no test covers it: write a new test or log a bug

No AC may be left unchecked. Every AC must have a status: Covered / Partial / Not covered.

#### Step QA-3: Design fidelity audit (when approved design artifacts exist)

For any sprint involving UI changes, first check whether approved design artifacts exist for the changed areas. These may be HTML prototypes, design spec documents, or component descriptions in `Docs/Design/Visual/` or `Docs/Design/UX/`.

**If approved design artifacts exist:**
- Read each relevant design artifact
- Read the corresponding implementation files (`.tsx`, `.css`)
- Produce a comparison table: Component/Page | Design spec | Implementation | Match?
- Log every deviation as a bug in `Docs/sprint{N}_bug_report.md` before issuing any closure recommendation

**If no approved design artifacts exist** for the changed areas (e.g. a minor bug fix or small UI tweak): note "No approved design artifacts for this sprint's UI changes — design fidelity audit not applicable."

Code-level drift (wrong tokens, missing components, wrong layout structure, wrong colors) is QA's responsibility to catch and log. Gabriel's review is for subjective judgment only — not for catching things QA could have found from reading the code.

#### Step QA-4: Exploratory testing

Test complete user journeys, not just individual components:
- Navigate the full flow end-to-end: create → edit → delete → verify gone
- Verify empty states render with the correct message and action button
- Verify error states are handled: form validation, failed saves, missing data
- Check that navigating away and back preserves expected state (filters, selections, open panels)
- Test interactions that cross component boundaries

Log anything unexpected as a bug — even if it is not explicitly covered by a sprint AC.

#### Step QA-5: Build verification + final rendering checklist

After steps QA-1 through QA-4 are complete:

1. **If UI changes exist**, run:
   - `npm run build` inside `app/` — must complete with 0 errors
   - `npx tsc --noEmit` inside `app/` — must complete with 0 type errors (or confirm no new errors vs. pre-sprint baseline)
   Log both results in `sprint{N}_qa_review.md`.

2. Produce a **Final Rendering Check** for Gabriel — items that genuinely cannot be verified from code:
   - Perceived contrast and color appearance in the browser
   - Animations and transitions
   - Hover states that require a live pointer
   - Subjective visual feel
   - **Target: 5 items or fewer.** If QA has done its job in steps QA-1 through QA-4, the remaining items for Gabriel should be a short list of truly subjective things.

3. Issue the closure recommendation:
   - If the rendering checklist is non-empty: **CONDITIONAL CLOSE SPRINT** — pending Gabriel's final rendering check
   - If no UI changes: standard **CLOSE SPRINT**

**Key principle:** QA must log and resolve (via the bug loop) any deviation it can detect from code before issuing a closure recommendation. Gabriel's visual inspection is a product approval step, not a first-line QA step. If Gabriel finds something in the browser that QA could have caught from reading the code, that is a QA failure.

Mark each QA task ✅ in `Docs/sprint{N}.md` as it completes.

---

## Step 4 — Bug Resolution Loop

After QA tasks complete for a section, check `Docs/sprint{N}_bug_report.md` for open bugs.

### Loop until QA recommends closure:

**If there are open P0 or P1 bugs:**

1. Spawn a **full-stack-developer** agent to fix the bugs:
   - Provide the bug report entries
   - Require root cause identification before any fix (use systematic-debugging approach)
   - Update bug status to **Resolved** in `Docs/sprint{N}_bug_report.md` once fixed
   - Run `npx vitest run` — confirm 0 failures

2. Spawn a **principal-architect** agent to Code Review the fix:
   - If the Architect rejects the code, they log feedback in `Docs/sprint{N}_qa_review.md` and you loop back to the Developer.
   - If approved, proceed to step 3.

3. Spawn a **qa-engineer** agent to re-verify:
   - Confirm the bug is resolved
   - Run the full test suite
   - Update `Docs/sprint{N}_qa_review.md` with re-verification results
   - Issue a recommendation: **CLOSE SPRINT** or **HOLD — bugs to fix**

3. Repeat until the QA recommendation is **CLOSE SPRINT**.

**If all remaining open bugs are P2:**
- Log them as carry-forwards — do not block sprint closure
- They move to the next sprint's carry-forwards section

---

## Step 5 — Sprint Closure Recommendation

When QA issues a **CLOSE SPRINT** recommendation:

1. **Finalize documents:**
   - `Docs/sprint{N}_qa_review.md` — QA records final test count, pass rate, AC coverage, and **closure recommendation**
   - `Docs/sprint{N}_bug_report.md` — all P0/P1 bugs resolved; P2 bugs noted as deferred
   - `Docs/sprint{N}.md` — update status from **In Progress** to **QA Recommended** (awaiting user approval)

2. **Record deferred items** in `Docs/sprint{N}.md` under a "Deferred to Sprint {N+1}" section:
   - Any P1 tasks not completed
   - Any P2 tasks explicitly deferred
   - Any open P2 bugs
   - Any acceptance criteria not yet covered

3. **Update `Docs/Sprint_Plan.md`** to mark Sprint N as Complete and note the delivered AC range.

4. **Commit to git** — create a local recovery point:
   - Stage all changes: `git add -A` inside the project root
   - Commit with message: `feat: complete sprint {N} — {sprint theme} ({X} tests passing)`
   - This is a local commit only — do **not** push to GitHub. Gabriel pushes after approving the sprint.

5. **Tell the user:**

> "Sprint {N} testing is complete. **QA recommends sprint closure.**
>
> **Delivered:** {list P0 items delivered}
> **Deferred to Sprint {N+1}:** {list carry-forwards, or 'none'}
> **Tests:** {X} passing, 0 failing
> **Git:** Local recovery point committed (`feat: complete sprint {N} — {theme}`)
>
> **Next steps:**
> - Review and test the implementation yourself
> - If you approve the sprint, push to GitHub: `git push origin main`
> - Then run `preparing-sprint` to plan Sprint {N+1}
> - If issues are found, report them and I'll continue bug fixing
>
> **Note:** Sprint documents remain in `Docs/` until you approve and prepare the next sprint."

---

## Agent Responsibility Reference

| Agent | When to spawn | Key outputs |
|---|---|---|
| **principal-architect** | Pre-sprint setup, Code Reviews (QG5) | Updated DB Schema, API Contract, Code Approvals / Reviews |
| **full-stack-developer** | Build tasks (P0 first, then P1) | Implemented features, passing tests |
| **qa-engineer** | Test tasks + re-verification after bug fixes | Updated qa_review doc, bug_report doc |

---

## Document Naming

| Document | File Name |
|---|---|
| Sprint plan | `Docs/sprint{N}.md` |
| QA Review Log | `Docs/sprint{N}_qa_review.md` |
| Bug Report | `Docs/sprint{N}_bug_report.md` |

All documents must use the templates in `.agents/skills/preparing-sprint/references/sprint-document-template.md`.

---

## Quality Gates (non-negotiable)

- No production code without a failing test first (TDD)
- `npx vitest run` must show 0 failures before any task is marked complete
- A bug fix requires root cause identification — no guessing
- Sprint execution does not complete while any P0 or P1 bug is open
- **QA recommends closure** — the sprint does not self-close
- **User approves sprint completion** — final authority rests with Gabriel, not QA
- **For UI sprints: `npm run build` inside `app/` passes with 0 errors before closure recommendation**
- **For UI sprints: QA review Section 3 contains a populated Visual Inspection Checklist for Gabriel to complete in the browser**
