# Document Taxonomy & Organization
## Styrvik Launch Control App

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-22 | Claude Sonnet 4.5 | Initial taxonomy defining document types and organization structure |
| v1.1 | 2026-04-03 | Product Manager | Added MCP_Contract.md as a Living Specification alongside API_Contract.md |
| v1.2 | 2026-04-05 | Tech Lead | Split API_Contract.md into 9 domain files + 1 common conventions file + index (S21-08). Updated directory structure, Living Specifications table, Agent Usage table, and Token Optimization section. |

---

## Directory Structure

```
Docs/
├── Design/                          # Design specifications (timeless reference)
│   ├── Product/                     # Product design
│   │   ├── evaluation-groups.md
│   │   └── readiness-dashboard.md
│   ├── UX/                          # UX design
│   │   ├── User_Flows.md
│   │   └── User_Stories.md
│   ├── Visual/                      # Visual design
│   │   └── Design_System.md
│   └── Technical/                   # Technical architecture
│       ├── Architecture_Spec.md
│       └── Security_Policy.md
│
├── Archive/                         # Historical artifacts
│   ├── plans/                       # Execution plans (post-implementation)
│   │   └── YYYY-MM-DD-feature-plan.md
│   ├── sprints/                     # Completed sprints
│   │   ├── sprint1.md
│   │   ├── sprint1_qa_review.md
│   │   └── sprint1_bug_report.md
│   └── prompthistory.md             # Session logs
│
├── API_Contract.md                  # Living REST API index (root) — no endpoint definitions
├── API_Contract_Common.md           # Shared conventions (auth, error format, date format, pagination)
├── API_Contract_Requirements.md     # /api/requirements endpoints
├── API_Contract_Solutions.md        # /api/solutions endpoints
├── API_Contract_Criteria.md         # /api/criteria endpoints
├── API_Contract_Plan.md             # /api/plan/rows endpoints (CRUD, deps, sort, cascade)
├── API_Contract_Readiness.md        # /api/readiness endpoints
├── API_Contract_Coverage.md         # /api/coverage endpoints
├── API_Contract_Calendar.md         # /api/calendar endpoints
├── API_Contract_Export.md           # /api/export and /api/import endpoints
├── MCP_Contract.md                  # Living MCP server specification (root)
├── PRD.md                           # Product Requirements Document (root)
├── Sprint_Plan.md                   # Master sprint tracker (root)
├── sprint{N}.md                     # Current sprint plan
├── sprint{N}_qa_review.md           # Current sprint QA log
├── sprint{N}_bug_report.md          # Current sprint bugs
├── tasks.md                         # Active task tracking
├── Dev-Prod-Strategy.md             # Operations docs
└── Bugs_User_Reported.md            # Bug tracking
```

---

## Document Type Definitions

### 1. Design Specifications (Docs/Design/)
**Purpose:** Timeless reference documents explaining architectural decisions, design rationale, and system design.

**Retention:** Permanent - these are the "blueprints" of the system.

**Subtypes:**

| Subtype | Location | Examples | What Goes Here |
|---------|----------|----------|----------------|
| **Product Design** | `Design/Product/` | Feature design docs | Problem statement, approach alternatives, architectural decisions, data model rationale, trade-off analysis |
| **UX Design** | `Design/UX/` | `User_Flows.md`, `User_Stories.md` | User journeys, information architecture, interaction patterns, error/empty states |
| **Visual Design** | `Design/Visual/` | `Design_System.md` | Brand identity, design tokens, component visual specs, typography, color system |
| **Technical Architecture** | `Design/Technical/` | `Architecture_Spec.md`, `Security_Policy.md` | System architecture, technology decisions, security policies, deployment strategies |

**Naming convention:** `feature-name.md` or `Component_Name.md`

---

### 2. Living Specifications (Docs/ root)
**Purpose:** Actively maintained reference documents that evolve with the system.

**Retention:** Permanent - frequently consulted and updated.

| Document | Purpose | Update Frequency |
|----------|---------|------------------|
| `API_Contract.md` | REST API index — domain file table and agent loading guide. No endpoint definitions. | When domain files are added or renamed |
| `API_Contract_Common.md` | Shared conventions: base URL, auth, error format, date format, pagination, ID types | When shared conventions change |
| `API_Contract_Requirements.md` | `/api/requirements` endpoints | When requirements API changes |
| `API_Contract_Solutions.md` | `/api/solutions` endpoints | When solutions API changes |
| `API_Contract_Criteria.md` | `/api/criteria` endpoints | When criteria API changes |
| `API_Contract_Plan.md` | `/api/plan/rows` endpoints (all sub-resources) | When plan API changes |
| `API_Contract_Readiness.md` | `/api/readiness` endpoints | When readiness API changes |
| `API_Contract_Coverage.md` | `/api/coverage` endpoints | When coverage API changes |
| `API_Contract_Calendar.md` | `/api/calendar` endpoints | When calendar API changes |
| `API_Contract_Export.md` | `/api/export` and `/api/import` endpoints | When export/import API changes |
| `MCP_Contract.md` | MCP server tool documentation and behaviour | Every MCP tool change |
| `PRD.md` | Product requirements and scope | Major feature additions |
| `Architecture_Spec.md` | System architecture overview | Architectural changes |

**Version control:** Maintain version history table at bottom of document.

---

### 3. Sprint Documents (Docs/ root)
**Purpose:** Active sprint planning, execution, and tracking.

**Retention:** Move to `Archive/sprints/` when preparing the **next** sprint (not when QA passes).

| Document | Active Location | Archive Location | When to Archive |
|----------|----------------|------------------|-----------------|
| `sprint{N}.md` | `Docs/` | `Docs/Archive/sprints/` | When preparing sprint {N+1} |
| `sprint{N}_qa_review.md` | `Docs/` | `Docs/Archive/sprints/` | When preparing sprint {N+1} |
| `sprint{N}_bug_report.md` | `Docs/` | `Docs/Archive/sprints/` | When preparing sprint {N+1} |

**Naming convention:** `sprint{N}.md` where {N} is sprint number (e.g., `sprint10.md`)

**Archiving trigger:** The `preparing-sprint` skill archives the previous sprint's documents before creating the new sprint plan. This ensures user acceptance is complete and any user-detected issues have been addressed.

---

### 4. Execution Plans (Docs/Archive/plans/)
**Purpose:** Step-by-step implementation instructions generated during planning phase.

**Retention:** Archive when preparing the next sprint (not immediately after implementation).

**Location:** `Docs/Archive/plans/` (never kept in root)

**Naming convention:** `YYYY-MM-DD-feature-name-plan.md`

**Content:** Detailed implementation steps, code snippets, command sequences, test scripts.

**Value:** Historical artifact only - useful for understanding what was done, but not needed for ongoing reference.

**Archiving trigger:** Plans created during sprint {N} are archived when preparing sprint {N+1}, after user acceptance is complete.

---

### 5. Operational Documents (Docs/ root)
**Purpose:** Ongoing operational tracking and processes.

**Retention:** Permanent, but consider archiving when stale.

| Document | Purpose | Primary Consumer |
|----------|---------|-------------------|
| `Sprint_Plan.md` | Master sprint tracker (all sprints overview) | **product-owner only** |
| `tasks.md` | Active task tracking (cross-sprint) | All agents |
| `Dev-Prod-Strategy.md` | Dev/prod environment strategy | Operations |
| `Bugs_User_Reported.md` | User-reported bug tracking | QA, product-owner |
| `feedback.md` | User feedback log | QA, product-owner |

---

### 6. Historical Archives (Docs/Archive/)
**Purpose:** Completed work artifacts for historical reference.

**Subfolders:**
- `Archive/sprints/` - Completed sprint documents
- `Archive/plans/` - Executed implementation plans
- `Archive/prompthistory.md` - Session logs (ignored by Claude)

---

## Migration Rules

### When to Archive

| Document Type | Trigger | Destination |
|---------------|---------|-------------|
| Sprint documents | **Preparing next sprint** (after user acceptance) | `Archive/sprints/` |
| Execution plans | **Preparing next sprint** (after user acceptance) | `Archive/plans/` |
| Design specs | **Never** (unless obsolete) | Keep in `Design/` |
| Living specs | **Never** (unless deprecated) | Keep in root |

**Critical:** Archiving happens when preparing sprint {N+1}, NOT when QA recommends closure for sprint {N}. This allows for:
1. User manual testing after QA testing completes
2. User-detected issues to be addressed
3. Corrective plans to be created if needed
4. **User approval** of sprint completion before archiving

### When to Move to Design/

| Current Location | Move To | Condition |
|-----------------|---------|-----------|
| `Docs/User_Flows.md` | `Design/UX/` | If timeless reference |
| `Docs/User_Stories.md` | `Design/UX/` | If timeless reference |
| `Docs/Design_System.md` | `Design/Visual/` | If timeless reference |
| `Docs/Architecture_Spec.md` | `Design/Technical/` | If not updated frequently |
| `Docs/Security_Policy.md` | `Design/Technical/` | If timeless reference |

**Living specs** (API_Contract, PRD) stay in root because they're consulted frequently.

---

## Claude Agent Usage

### Which documents should agents read?

| Agent Type | Primary References | Secondary References |
|------------|-------------------|---------------------|
| `product-owner` | `PRD.md`, `tasks.md` | `Design/Product/`, sprint docs |
| `ux-designer` | `Design/UX/`, `PRD.md` | `User_Stories.md` |
| `visual-designer` | `Design/Visual/Design_System.md` | `Design/UX/` |
| `tech-lead` | `Architecture_Spec.md`, `API_Contract.md` (index), relevant `API_Contract_*.md` domain files, `MCP_Contract.md`, `Design/Technical/` | `PRD.md` |
| `full-stack-developer` | `API_Contract.md` (index), then relevant `API_Contract_*.md` domain files + `API_Contract_Common.md`, `MCP_Contract.md`, current sprint doc | `Design/Technical/`, `Design/Product/` |
| `qa-engineer` | Current sprint doc, `API_Contract.md` (index), relevant `API_Contract_*.md` domain files, `MCP_Contract.md` | Test plans in sprint docs |

**Agents should NEVER read:** `Archive/plans/` (execution artifacts), `Archive/prompthistory.md`

---

## Skills & CLAUDE.md References

### Skills that need updating:
- `document-control` - Update to handle Design/ subfolder structure
- `preparing-sprint` - **CRITICAL:** Archive previous sprint docs AND execution plans to Archive/ when preparing new sprint
- `executing-sprint` - No archiving - plans stay in `Docs/plans/` during execution

### CLAUDE.md Sprint Document Naming:
Current convention remains at root during active sprint:
- `Docs/sprint{N}.md`
- `Docs/sprint{N}_qa_review.md`
- `Docs/sprint{N}_bug_report.md`

When preparing sprint {N+1} → move to `Docs/Archive/sprints/`

### Archiving Workflow (preparing-sprint skill):

```
preparing-sprint begins:
├─ Step 1: Archive previous sprint documents
│   ├─ Move Docs/sprint{N}.md → Archive/sprints/
│   ├─ Move Docs/sprint{N}_qa_review.md → Archive/sprints/
│   └─ Move Docs/sprint{N}_bug_report.md → Archive/sprints/
│
├─ Step 2: Archive execution plans from previous sprint
│   └─ Move Docs/plans/*.md → Archive/plans/
│       (Only move plans created during sprint {N})
│
└─ Step 3: Create new sprint {N+1} plan
    └─ Docs/sprint{N+1}.md
```

**Important:** Plans created during sprint planning stay in `Docs/plans/` during execution. They are only archived when preparing the **next** sprint, after user acceptance.

---

## Example: Full Lifecycle

### Scenario 1: Normal Flow - Feature "Evaluation Groups"

1. **Design Phase** → Creates: `Docs/Design/Product/evaluation-groups.md`
   - Problem statement, alternatives, architectural decisions
   - Permanent location - never moves

2. **Sprint Planning (Sprint 3)** → Creates: `Docs/plans/2026-03-18-evaluation-groups-plan.md`
   - Step-by-step implementation plan
   - Stays in `plans/` during sprint 3

3. **Implementation (Sprint 3)** → Updates: `Docs/sprint3.md`, `API_Contract.md`
   - Sprint doc tracks progress
   - API contract updated with new endpoints

4. **QA (Sprint 3)** → Updates: `Docs/sprint3_qa_review.md`, `Docs/sprint3_bug_report.md`
   - QA logs defects and verifies fixes
   - **QA recommends sprint closure** (all tests pass)

5. **User Acceptance (Sprint 3)** → User tests and **approves sprint completion**
   - Sprint 3 docs **remain in root** (not archived yet)

6. **Preparing Sprint 4** → `preparing-sprint` skill archives:
   - `sprint3.md` → `Archive/sprints/sprint3.md`
   - `sprint3_qa_review.md` → `Archive/sprints/sprint3_qa_review.md`
   - `sprint3_bug_report.md` → `Archive/sprints/sprint3_bug_report.md`
   - `plans/2026-03-18-evaluation-groups-plan.md` → `Archive/plans/2026-03-18-evaluation-groups-plan.md`

**Result:**
- Design doc stays in `Design/Product/` for future reference
- Execution plan archived when preparing sprint 4
- Sprint 3 artifacts archived when preparing sprint 4
- API contract updated in root

---

### Scenario 2: User Finds Major Issue After QA

1. **Sprint 5 QA testing completes** → **QA recommends closure**
   - `Docs/sprint5.md`, `Docs/sprint5_qa_review.md` remain in root
   - User has not yet approved sprint completion

2. **User manual testing** → Detects major issue requiring dedicated sprint
   - Issue is not a simple bug - requires design/planning

3. **Problem analysis** → Creates: `Docs/Design/Product/sprint5-correction.md`
   - User and Product Owner agree on fix approach
   - Design rationale documented (permanent reference)

4. **Corrective sprint planning** → Creates: `Docs/plans/2026-03-22-sprint5-correction-plan.md`
   - Sprint 6 is dedicated to fixing sprint 5 issue
   - Sprint 6 is based on the correction plan, not normal backlog

5. **Sprint 6 execution** → `Docs/sprint6.md` tracks corrective work
   - Implements the agreed correction plan

6. **Sprint 6 QA** → **QA recommends closure** (corrective work verified)
   - `Docs/sprint6_qa_review.md` documents testing

7. **User acceptance** → **User approves sprint 6 completion**

8. **Preparing Sprint 7** → `preparing-sprint` skill archives:
   - **Sprint 5 docs** → `Archive/sprints/` (finally archived!)
   - **Sprint 6 docs** → `Archive/sprints/`
   - `plans/2026-03-22-sprint5-correction-plan.md` → `Archive/plans/`

**Result:**
- Sprint 5 docs stayed in root through sprint 6 (user issue resolution)
- Correction design doc stays in `Design/Product/` (permanent)
- All sprint docs archived when preparing sprint 7
- User acceptance ensured before archiving

---

## Decision: What Goes Where?

Use this decision tree:

```
Is it a step-by-step implementation instruction?
├─ YES → Archive/plans/ (archive immediately after execution)
└─ NO
    ├─ Is it explaining "why we designed it this way"?
    │   ├─ YES → Design/{Product|UX|Visual|Technical}/
    │   └─ NO
    │       ├─ Is it sprint planning/tracking?
    │       │   ├─ YES → Root (move to Archive/sprints/ when sprint closes)
    │       │   └─ NO
    │       │       ├─ Is it actively updated and frequently consulted?
    │       │       │   ├─ YES → Root (living spec)
    │       │       │   └─ NO → Archive/
```

---

## Token Optimization

**High token cost (avoid loading):**
- ❌ `Archive/plans/` - Execution artifacts (large, historical)
- ❌ `Archive/prompthistory.md` - Session logs (ignored via .claudeignore)
- ❌ `Archive/sprints/` - Old sprint docs (historical)

**Medium token cost (load selectively):**
- ⚠️ `Design/UX/User_Flows.md` - Large but valuable for UX work
- ⚠️ `API_Contract_Plan.md` - Largest domain file; load only for plan feature work

**Low token cost (always safe to load):**
- ✅ `API_Contract.md` - Index only; always safe to load for orientation
- ✅ `API_Contract_Common.md` - Shared conventions; load alongside any domain file

**Low token cost (always safe to load):**
- ✅ `Design/Product/*.md` - Focused design docs
- ✅ `Design/Technical/*.md` - Architecture references
- ✅ Current sprint docs - Active work tracking
- ✅ `PRD.md` - Product reference

---

## Implementation Checklist

- [ ] Create `Docs/Design/` folder structure
- [ ] Create `Docs/Archive/sprints/` folder
- [ ] Move existing documents to new structure
- [ ] Update `.claudeignore` if needed
- [ ] Update `document-control` skill
- [ ] Update `preparing-sprint` skill
- [ ] Update `executing-sprint` skill
- [ ] Update CLAUDE.md with new structure
- [ ] Verify all references in skills point to correct locations
