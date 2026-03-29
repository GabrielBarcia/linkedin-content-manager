---
name: document-control
description: Apply whenever you create or modify any file inside the Docs/ directory. This skill is mandatory for all documents in Docs/ — do not skip it even if the change is small. It ensures every document carries a version history table so changes are always traceable.
---

# Document Control

## Scope
This skill applies to every file inside the `Docs/` directory. Any time you create a new document there or edit an existing one, you must maintain the Document Control block.

## Core Pattern
Every document in `Docs/` must end with a Document Control table, preceded by a `---` horizontal rule and the `## Document Control` heading.

```markdown
---
## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-02-28 | Product Manager | Initial creation. |
| v1.1 | 2026-03-01 | Product Manager | Added sections X and Y. |
```

## Implementation Steps

1. **Check for an existing block** — scan the bottom of the file for a `## Document Control` table.

2. **If missing** — add the block at the very end of the file:
   ```
   ---
   ## Document Control

   | Version | Date | Author | Description |
   | :--- | :--- | :--- | :--- |
   | v1.0 | YYYY-MM-DD | [your role] | Initial creation. |
   ```

3. **If present** — append a new row. Do not edit existing rows.
   - Minor update (adding content, fixing wording): increment minor version (`v1.0` → `v1.1`)
   - Major rewrite or structural change: increment major version (`v1.1` → `v2.0`)

4. **Date** — use today's date in `YYYY-MM-DD` format.

5. **Author** — use your current agent role (e.g., `Product Manager`, `Tech Lead`, `QA Engineer`). If you are not acting in a named role, use `Claude Code`.

6. **Description** — one sentence summarising what changed or was added.
