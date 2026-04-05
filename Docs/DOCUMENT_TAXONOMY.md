# Document Taxonomy & Organization
## Styrvik LinkedIn Content Engine

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-05 | Principal Architect | Initial taxonomy defining document types and organization structure specifically mapped for the LinkedIn Content Engine project. |

---

## Directory Structure

```
Docs/
├── Design/                          # Design specifications (timeless reference)
│   ├── Product/                     # Product design
│   │   ├── Growth_Strategy.md
│   │   └── Pipeline_Requirements.md
│   ├── UX/                          # UX design
│   │   ├── User_Flows.md
│   │   └── User_Stories.md
│   ├── Visual/                      # Visual design
│   │   ├── Design_System.md
│   │   └── Prototypes/
│   └── Technical/                   # Technical architecture
│       ├── Architecture.md
│       └── Security_Policy.md
│
├── Archive/                         # Historical artifacts
│   ├── plans/                       # Execution plans (post-implementation)
│   ├── sprints/                     # Completed sprints
│   └── prompthistory.md             # Session logs
│
├── API_Contract.md                  # Living REST API endpoints bridging Next.js and FastAPI
├── schema.sql                       # Database definition schema (Living document)
├── PRD.md                           # Product Requirements Document (root)
├── Sprint_Plan.md                   # Master sprint tracker (root)
├── sprint{N}.md                     # Current sprint plan
├── sprint{N}_qa_review.md           # Current sprint QA log
├── sprint{N}_bug_report.md          # Current sprint bugs
├── tasks.md                         # Active task tracking
└── Dev-Prod-Strategy.md             # Operations docs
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
| **Technical Architecture** | `Design/Technical/` | `Architecture.md` | System architecture, technology decisions, security policies, deployment strategies |

**Naming convention:** `feature-name.md` or `Component_Name.md`

---

### 2. Living Specifications (Docs/ root)
**Purpose:** Actively maintained reference documents that evolve with the system.

**Retention:** Permanent - frequently consulted and updated.

| Document | Purpose | Primary Consumer |
|----------|---------|-------------------|
| `API_Contract.md` | REST API endpoints index. | Developers |
| `schema.sql` | Exact PostgreSQL DDL commands for DB | Developers / Database |
| `PRD.md` | Product requirements and scope | Entire Team |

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

**Archiving trigger:** The `preparing-sprint` skill archives the previous sprint's documents before creating the new sprint plan. This ensures user acceptance is complete and any user-detected issues have been addressed.

---

### 4. Execution Plans (Docs/Archive/plans/)
**Purpose:** Step-by-step implementation instructions generated during planning phase.

**Retention:** Archive when preparing the next sprint (not immediately after implementation).

**Location:** `Docs/Archive/plans/` (never kept in root)

**Naming convention:** `YYYY-MM-DD-feature-name-plan.md`

**Content:** Detailed implementation steps, code snippets, command sequences, test scripts.

---

### 5. Operational Documents (Docs/ root)
**Purpose:** Ongoing operational tracking and processes.

**Retention:** Permanent, but consider archiving when stale.

| Document | Purpose | Primary Consumer |
|----------|---------|-------------------|
| `Sprint_Plan.md` | Master sprint tracker (all sprints overview) | **product-owner only** |
| `tasks.md` | Active task tracking (cross-sprint) | All agents |
| `Dev-Prod-Strategy.md` | Dev/prod environment strategy | Operations |

---

## Migration Rules

### When to Archive

| Document Type | Trigger | Destination |
|---------------|---------|-------------|
| Sprint documents | **Preparing next sprint** (after user acceptance) | `Archive/sprints/` |
| Execution plans | **Preparing next sprint** (after user acceptance) | `Archive/plans/` |
| Design specs | **Never** (unless obsolete) | Keep in `Design/` |
| Living specs | **Never** (unless deprecated) | Keep in root |

---

## Claude Agent Usage

**Which documents should agents read?**

| Agent Type | Primary References | Secondary References |
|------------|-------------------|---------------------|
| `product-owner` | `PRD.md`, `tasks.md` | `Design/Product/`, sprint docs |
| `ux-designer` | `Design/UX/`, `PRD.md` | `User_Stories.md` |
| `visual-designer` | `Design/Visual/Design_System.md` | `Design/UX/` |
| `tech-lead` | `Architecture.md`, `API_Contract.md`, `schema.sql`, `Design/Technical/` | `PRD.md` |
| `full-stack-developer`| `API_Contract.md`, `schema.sql`, current sprint doc | `Design/Technical/`, `Design/Product/` |
| `qa-engineer` | Current sprint doc, `API_Contract.md` | Test plans in sprint docs |

**Agents should NEVER read:** `Archive/plans/` (execution artifacts), `Archive/prompthistory.md`
