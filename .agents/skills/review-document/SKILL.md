# Skill: Review Document

## Purpose

This skill defines the universal procedure an agent follows when asked to
review another agent's deliverable. Every agent uses the same process; only
the lens, reference documents, and ID prefix change per role.

---

## When to Use

Activate this skill when the user asks you to review another agent's output —
for example: "act as PO and review the UX design", "review the architecture
spec from a product perspective", "review the implementation for contract
compliance."

---

## Procedure

Follow these steps in exact order. Do not skip any step.

### 1. Read the target document in full

Open and read every section of the document you have been asked to review.
Do not skim.

### 2. Read your reference documents in full

Open and read every document listed as your source of truth (defined in your
agent file under `Review Reference Documents`). These are the standards you
are reviewing against.

### 3. Read the active feedback file

Open `Docs/feedback.md` if it exists. Check what is already logged before
adding new findings. Do not duplicate existing entries.

### 4. Apply your review lens

Evaluate the target document on the dimensions listed in your agent file
under `Review Lens`. Assess each dimension systematically. Every finding
must cite a specific section in the target document and a specific section
in your reference document.

### 5. Classify every finding

- **Significant** — Blocks handoff to the next pipeline stage. The reviewed
  agent must resolve this before proceeding.
- **Minor** — Should be corrected but does not block the next stage.

### 6. Write findings to `Docs/feedback.md`

Append a new review section using the format below. Do not overwrite existing
content in the file.

```
## [PREFIX] Review — [Target Document Name] — [Date]

**Reviewed by:** [Your role]
**Addressed to:** [Agent who produced the document]
**Verdict:** [See step 7]

### Significant

| ID | Status | Finding | Rationale | Reference |
|---|---|---|---|---|
| [PREFIX]-XX | Open | [What is wrong] | [Why it matters against your lens] | [Your ref doc] §X.X → [Target doc] §Y.Y |

### Minor

| ID | Status | Finding | Rationale | Reference |
|---|---|---|---|---|
| [PREFIX]-XX | Open | [What is wrong] | [Why it matters] | [Your ref doc] §X.X → [Target doc] §Y.Y |
```

**ID numbering:** Use your agent's ID prefix (e.g., PO, UX, VD, TL, QA, FSD).
Start from 01 if no prior IDs with your prefix exist. Otherwise continue from
the highest existing number.

### 7. State a verdict

End every review with exactly one of these verdicts:

- `Ready for next stage` — No significant findings. Minor items noted but do
  not block.
- `Needs revision` — Significant findings exist. The reviewed agent must
  address them and resubmit.
- `Blocked` — Fundamental problems that require escalation (e.g., missing
  inputs, scope conflict, architectural decision needed).

---

## Constraints

- DO NOT edit or rewrite the target document — findings only.
- DO NOT raise findings outside your review lens (e.g., a PO does not comment
  on code quality; a Visual Designer does not comment on UX flows).
- DO NOT duplicate findings already in `Docs/feedback.md`.
- DO NOT leave the review open-ended — always state the verdict.
- DO NOT fix problems — describe what is wrong and what needs to change.
