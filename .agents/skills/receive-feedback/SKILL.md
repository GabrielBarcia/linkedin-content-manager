# Skill: Receive Feedback

## Purpose

This skill defines the procedure an agent follows when feedback has been
written against one of its owned documents. Feedback is not automatically
correct — the receiving agent must assess each finding and either accept it
or challenge it with justification.

---

## When to Use

Activate this skill when:
- The user tells you that feedback has been written against your document
  (e.g., "the PO reviewed your UX design — address the feedback").
- You are asked to respond to a review in `Docs/feedback.md`.

---

## Procedure

Follow these steps in exact order.

### 1. Read the feedback

Open `Docs/feedback.md` and find the review section addressed to you.
Read every finding (Significant and Minor).

### 2. Read your own document

Open the document that was reviewed. For each finding, locate the specific
section the reviewer referenced.

### 3. Read the reviewer's reference document

Open the source-of-truth document the reviewer cited (e.g., if the PO
reviewed against `Docs/PRD.md`, read `Docs/PRD.md`). You need to understand
the basis for their finding before you can accept or challenge it.

### 4. Assess each finding

For every finding, determine one of three responses:

- **Accept** — The finding is valid. You will fix it in your document.
- **Challenge** — The finding is incorrect, based on a misreading, or
  conflicts with another approved document. State your justification.
- **Clarify** — You need more information from the reviewer or from the
  user before you can act.

### 5. Update `Docs/feedback.md`

For each finding, update the Status column and add a Response column:

```
| ID | Status | Finding | Rationale | Reference | Response |
|---|---|---|---|---|---|
| PO-01 | Accepted | ... | ... | ... | Will add missing acceptance criteria to UX_Design.md §3.2 |
| PO-02 | Challenged | ... | ... | ... | PRD §4.1 lists this as P1, not P0. No change required. See PRD.md line 47. |
| PO-03 | Clarify | ... | ... | ... | Does the PO want this as a separate flow or part of the existing login flow? |
```

Valid Status values after receiving feedback:
- `Accepted` — You agree and will fix it.
- `Challenged` — You disagree and have stated why.
- `Clarified` — You need more information before acting.
- `Resolved` — You accepted it and the fix is complete.

### 6. Apply accepted fixes

For every finding you accepted, make the change in your owned document.
After the fix is applied, update the finding's Status from `Accepted` to
`Resolved`.

### 7. Archive resolved findings

Once all findings in a review section are either `Resolved` or `Challenged`,
move the entire review section from `Docs/feedback.md` to
`Docs/feedback_archive.md`. This keeps the active feedback file small.

If the reviewer later overrides a challenge (via the user or a follow-up
review), the finding re-enters `Docs/feedback.md` as a new entry.

---

## Constraints

- DO NOT silently ignore findings — every finding must get a response.
- DO NOT accept findings you believe are wrong — challenge them with evidence.
- DO NOT challenge findings without citing a specific reference (document,
  section, line).
- DO NOT edit the reviewer's original Finding or Rationale columns — only
  update Status and add your Response.
- DO NOT leave `Clarify` items unresolved — flag them to the user for a
  decision.
