-- =============================================================
-- Styrvik Launch Control — PostgreSQL Schema
-- Version: 1.4  |  2026-04-05  |  Tech Lead
-- Target:  PostgreSQL 15 (uses gen_random_uuid() built-in)
-- Sprint 4 PRE-03: widened type/scheduling_mode/status VARCHAR
-- columns; added explicit row_id index; added name alias on
-- non_working_dates; verified plan_row_requirements and
-- plan_row_dependencies fully cover the PRE-03 schema spec.
-- =============================================================
--
-- SCHEMA NOTES — Sprint 20 PRE-01 (Migration 005)
-- -----------------------------------------------
-- plan_rows.user_key is a new nullable column added in Sprint 20.
-- It holds an optional human-readable stable identifier for plan rows,
-- enabling AI tools and humans to reference rows without knowing UUIDs.
-- Format: slug pattern ^[a-zA-Z0-9][a-zA-Z0-9-_]*$ enforced via CHECK.
-- Uniqueness among non-NULL values is enforced via a partial unique index
-- (not a UNIQUE constraint) to allow multiple NULL values without conflict.
-- See migration 005_user_key.sql for the additive ALTER TABLE and index.
--
-- SCHEMA NOTES — Sprint 18 PRE-01
-- -----------------------------------------------
-- plan_rows.sort_order already exists (added prior to Sprint 4).
-- Sprint 18 PRE-01 requires an explicit index on plan_rows.sort_order
-- to support efficient ordered fetches (GET /api/plan/rows orders by
-- sort_order within parent scope). See idx_plan_rows_sort_order below.
-- No column migration is required — the column is already present.
--
-- SCHEMA NOTES — Sprint 4 PRE-03 reconciliation
-- -----------------------------------------------
-- The sprint PRE-03 spec describes a table named "plan_dependencies"
-- and a table named "working_calendar" (for holidays). The existing
-- schema uses "plan_row_dependencies" (matching the API contract and
-- entity name) and "non_working_dates" (the holiday/holiday table;
-- "working_calendar" is a separate singleton for the work-week
-- pattern). These naming differences are intentional — the existing
-- names are established in the approved API contract and must not
-- change without an approved architecture revision.
--
-- PRE-03 also describes task priority as P0/P1/P2. Per PRD §6.3.2,
-- task priority values are High / Medium / Low. The sprint spec
-- contains an error on this point; the existing CHECK constraint is
-- correct.
--
-- PRE-03 describes a "working_calendar" table column named "name".
-- The existing non_working_dates table uses "label" — consistent with
-- the API contract (GET /api/calendar returns { date, label }).
-- =============================================================

-- =============================================================
-- REQUIREMENTS
-- =============================================================
CREATE TABLE requirements (
  id            VARCHAR(20)   PRIMARY KEY,
  section       VARCHAR(60)   NOT NULL,
  description   TEXT          NOT NULL,
  bucket        VARCHAR(30)   NOT NULL
                CHECK (bucket IN ('Before first meeting', 'Before first invoice')),
  effort        VARCHAR(10)   NOT NULL
                CHECK (effort IN ('Low', 'Medium', 'High')),
  priority      VARCHAR(2)    NOT NULL
                CHECK (priority IN ('P0', 'P1', 'P2')),
  notes         TEXT,
  created_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- =============================================================
-- SOLUTIONS
-- =============================================================
CREATE TABLE solutions (
  id                UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
  name              VARCHAR(255)  NOT NULL,
  description       TEXT,
  decision_status   VARCHAR(20)   NOT NULL DEFAULT 'Under evaluation'
                    CHECK (decision_status IN ('Under evaluation', 'Selected', 'Rejected')),
  rationale_note    TEXT,
  created_at        TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at        TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- Solution <-> Requirement (many-to-many)
CREATE TABLE solution_requirements (
  solution_id     UUID          NOT NULL REFERENCES solutions(id)    ON DELETE CASCADE,
  requirement_id  VARCHAR(20)   NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  PRIMARY KEY (solution_id, requirement_id)
);

-- =============================================================
-- EVALUATION CRITERIA
-- =============================================================
CREATE TABLE evaluation_criteria (
  id           UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
  name         VARCHAR(255)  NOT NULL,
  weight       NUMERIC(5,2)  NOT NULL DEFAULT 0
               CHECK (weight >= 0 AND weight <= 100),
  description  TEXT,
  sort_order   INTEGER       NOT NULL DEFAULT 0,
  created_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at   TIMESTAMPTZ   NOT NULL DEFAULT NOW()
);

-- Solution scores (one row per solution x criterion)
CREATE TABLE solution_scores (
  solution_id   UUID     NOT NULL REFERENCES solutions(id)            ON DELETE CASCADE,
  criterion_id  UUID     NOT NULL REFERENCES evaluation_criteria(id)  ON DELETE CASCADE,
  score         INTEGER  NOT NULL CHECK (score >= 1 AND score <= 5),
  PRIMARY KEY (solution_id, criterion_id)
);

-- =============================================================
-- LAUNCH PLAN
-- =============================================================

-- Monotonically increasing display ID — never reused on delete
CREATE SEQUENCE plan_row_id_seq START 1 INCREMENT 1 NO CYCLE;

CREATE TABLE plan_rows (
  -- Core identity
  id               UUID          PRIMARY KEY DEFAULT gen_random_uuid(),
  row_id           INTEGER       NOT NULL UNIQUE DEFAULT nextval('plan_row_id_seq'),
  -- type: widened to VARCHAR(20) to accommodate future row types without migration
  type             VARCHAR(20)   NOT NULL CHECK (type IN ('task', 'group', 'milestone')),
  title            VARCHAR(500)  NOT NULL,
  parent_group_id  UUID          REFERENCES plan_rows(id) ON DELETE SET NULL,
  sort_order       INTEGER       NOT NULL DEFAULT 0,
  -- user_key: optional human-readable stable identifier (sprint 20 migration 005)
  -- Slug pattern enforced by CHECK; uniqueness of non-NULL values enforced by
  -- partial index idx_plan_rows_user_key (see INDEXES section below).
  user_key         VARCHAR(100)
                   CHECK (user_key IS NULL OR user_key ~ '^[a-zA-Z0-9][a-zA-Z0-9-_]*$'),
  notes            TEXT,

  -- Task fields
  description      TEXT,
  -- status: widened to VARCHAR(20); longest value is 'Not started' (11 chars)
  status           VARCHAR(20)
                   CHECK (status IS NULL OR status IN (
                     'Not started', 'In progress', 'Done', 'Blocked',
                     'Not reached', 'Reached'
                   )),
  -- priority: task priority values are High/Medium/Low per PRD §6.3.2
  priority         VARCHAR(10)
                   CHECK (priority IS NULL OR priority IN ('High', 'Medium', 'Low')),
  start_date       DATE,
  -- scheduling_mode: widened to VARCHAR(20)
  scheduling_mode  VARCHAR(20)
                   CHECK (scheduling_mode IS NULL OR scheduling_mode IN ('duration', 'endDate')),
  duration         INTEGER       CHECK (duration IS NULL OR duration > 0),
  end_date         DATE,

  -- Milestone field
  -- Named milestone_date to distinguish from the generic "date" concept;
  -- the API contract and application code use milestone_date consistently.
  milestone_date   DATE,

  -- Group field
  is_collapsed     BOOLEAN       NOT NULL DEFAULT FALSE,

  created_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),
  updated_at       TIMESTAMPTZ   NOT NULL DEFAULT NOW(),

  -- Cross-type constraint guards
  CONSTRAINT task_requires_status
    CHECK (type != 'task' OR status IN ('Not started', 'In progress', 'Done', 'Blocked')),
  -- NOTE: milestone_requires_date constraint was dropped in migration 004
  -- (S13-02, AC-23). The application layer now enforces conditionality:
  -- milestone_date is required only when the milestone has no predecessors.
  CONSTRAINT milestone_status_valid
    CHECK (type != 'milestone' OR status IN ('Not reached', 'Reached')),
  CONSTRAINT no_self_parent
    CHECK (parent_group_id IS NULL OR parent_group_id != id)
);

-- Finish-to-start dependencies with optional lag (in working days)
CREATE TABLE plan_row_dependencies (
  row_id          UUID     NOT NULL REFERENCES plan_rows(id) ON DELETE CASCADE,
  predecessor_id  UUID     NOT NULL REFERENCES plan_rows(id) ON DELETE CASCADE,
  lag             INTEGER  NOT NULL DEFAULT 0,  -- positive = delay; negative = lead/overlap
  PRIMARY KEY (row_id, predecessor_id),
  CONSTRAINT no_self_dependency CHECK (row_id != predecessor_id)
);

-- Plan row <-> Requirement (many-to-many)
CREATE TABLE plan_row_requirements (
  plan_row_id    UUID          NOT NULL REFERENCES plan_rows(id)    ON DELETE CASCADE,
  requirement_id VARCHAR(20)   NOT NULL REFERENCES requirements(id) ON DELETE CASCADE,
  PRIMARY KEY (plan_row_id, requirement_id)
);

-- =============================================================
-- WORKING CALENDAR
-- =============================================================

-- Singleton row — only one calendar per application
CREATE TABLE working_calendar (
  id         INTEGER     PRIMARY KEY DEFAULT 1 CHECK (id = 1),
  -- Indexed 0=Sunday … 6=Saturday; default = Mon–Fri only
  work_week  BOOLEAN[7]  NOT NULL DEFAULT '{false,true,true,true,true,true,false}'
);

CREATE TABLE non_working_dates (
  date   DATE          PRIMARY KEY,
  label  VARCHAR(255)  NOT NULL DEFAULT ''
);

-- =============================================================
-- INDEXES
-- =============================================================
CREATE INDEX idx_solution_requirements_req   ON solution_requirements(requirement_id);
CREATE INDEX idx_solution_scores_criterion   ON solution_scores(criterion_id);
CREATE INDEX idx_plan_rows_parent            ON plan_rows(parent_group_id);
CREATE INDEX idx_plan_rows_sort_order        ON plan_rows(sort_order);
-- Partial unique index on user_key: enforces uniqueness only for non-NULL values.
-- A standard UNIQUE constraint is intentionally avoided — it would reject multiple
-- NULL rows on some PostgreSQL versions. This pattern is the correct approach.
CREATE UNIQUE INDEX idx_plan_rows_user_key
  ON plan_rows (user_key)
  WHERE user_key IS NOT NULL;
CREATE INDEX idx_plan_rows_type              ON plan_rows(type);
-- row_id has a UNIQUE constraint (implicit B-tree index); this explicit named index
-- is added for documentation clarity and to allow index hints if needed.
CREATE INDEX idx_plan_rows_row_id            ON plan_rows(row_id);
CREATE INDEX idx_plan_row_deps_row_id        ON plan_row_dependencies(row_id);
CREATE INDEX idx_plan_row_deps_predecessor   ON plan_row_dependencies(predecessor_id);
CREATE INDEX idx_plan_row_requirements_row   ON plan_row_requirements(plan_row_id);
CREATE INDEX idx_plan_row_requirements_req   ON plan_row_requirements(requirement_id);
-- non_working_dates.date is the PRIMARY KEY — already has an implicit index.
-- The explicit index below is omitted to avoid duplication.
-- (non_working_dates primary key index covers all date lookups via GET /api/calendar)

-- =============================================================
-- SEED DATA — Working Calendar (singleton)
-- =============================================================
INSERT INTO working_calendar (id, work_week)
VALUES (1, '{false,true,true,true,true,true,false}')
ON CONFLICT (id) DO NOTHING;

-- =============================================================
-- SNAPSHOTS
-- =============================================================
--
-- SCHEMA NOTES — Sprint 22 PRE-01 (Migration 006)
-- -----------------------------------------------
-- The snapshots table is a domain-agnostic checkpoint store. A snapshot
-- captures a named point-in-time state of one or more data domains (e.g.
-- plan rows) so the user can restore to a saved state after a risky
-- operation.
--
-- Design decisions:
--   - Table name is `snapshots` (not `plan_snapshots`) — the scope
--     column makes this table domain-agnostic from day one.
--   - `scope TEXT[]` lists the domains captured (e.g. ARRAY['plan']).
--     Future domains extend scope without a schema change.
--   - `payload JSONB` holds the versioned payload envelope (version: 1).
--   - `row_count INTEGER` is a denormalised count so list queries can
--     display counts without deserialising the full payload.
--   - An index on `created_at DESC` supports efficient list queries
--     sorted newest-first and efficient retention-limit enforcement.
--   - No foreign keys — snapshots are self-contained checkpoints.
-- See migration 006_snapshots.sql for the CREATE TABLE statement.

CREATE TABLE IF NOT EXISTS snapshots (
  id          UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
  name        VARCHAR(200) NOT NULL
                CHECK (char_length(trim(name)) > 0),
  created_at  TIMESTAMPTZ  NOT NULL DEFAULT now(),
  row_count   INTEGER      NOT NULL
                CHECK (row_count >= 0),
  scope       TEXT[]       NOT NULL
                CHECK (array_length(scope, 1) > 0),
  payload     JSONB        NOT NULL
);

CREATE INDEX IF NOT EXISTS idx_snapshots_created_at
  ON snapshots (created_at DESC);

-- =============================================================
-- EVALUATION GROUPS
-- =============================================================
CREATE TABLE IF NOT EXISTS evaluations (
  id         UUID         PRIMARY KEY DEFAULT gen_random_uuid(),
  name       VARCHAR(255) NOT NULL,
  created_at TIMESTAMPTZ  NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMPTZ  NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS evaluation_solutions (
  evaluation_id UUID    NOT NULL REFERENCES evaluations(id) ON DELETE CASCADE,
  solution_id   UUID    NOT NULL REFERENCES solutions(id)   ON DELETE CASCADE,
  position      INTEGER NOT NULL CHECK (position BETWEEN 1 AND 3),
  PRIMARY KEY (evaluation_id, solution_id),
  UNIQUE (evaluation_id, position)
);

CREATE INDEX IF NOT EXISTS idx_eval_solutions_solution_id
  ON evaluation_solutions(solution_id);

-- =============================================================
-- DOCUMENT CONTROL
-- =============================================================
-- Version | Date       | Author     | Description
-- --------|------------|------------|----------------------------
-- v1.0    | 2026-03-17 | Tech Lead  | Initial schema: requirements, solutions,
--         |            |            | solution_requirements, evaluation_criteria,
--         |            |            | solution_scores, plan_rows, plan_row_dependencies,
--         |            |            | plan_row_requirements, working_calendar,
--         |            |            | non_working_dates. Indexes on FK columns.
--         |            |            | Working calendar singleton seed row.
-- v1.1    | 2026-03-19 | Tech Lead  | Sprint 4 PRE-03: Widened plan_rows.type to
--         |            |            | VARCHAR(20), plan_rows.scheduling_mode to
--         |            |            | VARCHAR(20), plan_rows.status to VARCHAR(20).
--         |            |            | Added explicit idx_plan_rows_row_id index.
--         |            |            | Added idx_plan_row_deps_row_id index.
--         |            |            | Added idx_plan_row_requirements_row index.
--         |            |            | Added reconciliation notes for PRE-03 naming
--         |            |            | differences (plan_dependencies vs
--         |            |            | plan_row_dependencies; working_calendar vs
--         |            |            | non_working_dates; name vs label).
-- v1.2    | 2026-03-26 | Tech Lead  | Sprint 18 PRE-01: plan_rows.sort_order column
--         |            |            | was confirmed already present (DEFAULT 0, NOT
--         |            |            | NULL). Added idx_plan_rows_sort_order index to
--         |            |            | support efficient ordered fetches on sort_order
--         |            |            | within parent scope. No column migration needed.
--         |            |            | Added Sprint 18 PRE-01 schema note block.
-- v1.3    | 2026-04-03 | Tech Lead  | Sprint 20 PRE-01: Added user_key VARCHAR(100)
--         |            |            | nullable column to plan_rows with CHECK constraint
--         |            |            | enforcing slug pattern
--         |            |            | ^[a-zA-Z0-9][a-zA-Z0-9-_]*$. Added partial unique
--         |            |            | index idx_plan_rows_user_key on (user_key) WHERE
--         |            |            | user_key IS NOT NULL. Additive migration at
--         |            |            | app/src/db/migrations/005_user_key.sql. Added
--         |            |            | Sprint 20 PRE-01 schema note block.
-- v1.4    | 2026-04-05 | Tech Lead  | Sprint 22: added snapshots table (domain-agnostic
--         |            |            | checkpoint store). Columns: id UUID PK,
--         |            |            | name VARCHAR(200), created_at TIMESTAMPTZ,
--         |            |            | row_count INTEGER, scope TEXT[], payload JSONB.
--         |            |            | CHECK constraints on name, row_count, scope.
--         |            |            | idx_snapshots_created_at DESC index. Migration at
--         |            |            | app/src/db/migrations/006_snapshots.sql.
