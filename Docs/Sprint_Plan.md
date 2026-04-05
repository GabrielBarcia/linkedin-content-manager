# Master Sprint Plan

| Version | Date | Author | Status |
| :--- | :--- | :--- | :--- |
| v2.0 | 2026-04-05 | Product Owner | **Active** (Granular Pivot) |

## Phase 1: The Foundation (Sprints 1-2)

### Sprint 1: Infrastructure & The Shell
**Goal:** Stand up the containers and basic network mapping.
*   **Scope:** Scaffold Docker-compose (Next.js, FastAPI, PostgreSQL).
*   **UI:** Create the generic Next.js `<Layout>` component (Sidebar, Header) based on `dashboard.html`.

### Sprint 2: Database Initialization & Pipeline API
*(Complete)* **Goal:** Configure the state machine for the Drafts.
*   **Scope:** Implement `schema.sql` via Python `asyncpg`.
*   **API:** Build `GET /pipeline/drafts` and `PUT /pipeline/drafts/{id}/status`.

## Phase 2: The CMS Modules (Sprints 3-4)

### Sprint 3: The Staging Board UI
**Goal:** Visualize the pipeline state.
*   **Scope:** Build the Kanban/Drafts Staging overview in Next.js using the V1 prototype styles.
*   **Integration:** Connect Next.js fetch hooks to the FastAPI Pipeline endpoints.

### Sprint 4: The Knowledge Vault 
**Goal:** Establish the Context Reference engine.
*   **API:** Implement `/vault/sources` metadata sync mapping to the host's directory files.
*   **UI:** Build the Knowledge Vault file browser table.

## Phase 3: The Generator Engine (Sprints 5-7)

### Sprint 5: The Editor Canvas
**Goal:** Build the right-side Native Text Editing panel.
*   **UI:** Build an isolated Markdown viewer/editor component.

### Sprint 6: The Interstitials & Conversational Chat UI
**Goal:** Build the Pillar selection and the left-side Chatbot UI.
*   **UI:** Build the "Start Interview" view and Chat timeline (mocking backend connections).

### Sprint 7: LLM LLM Orchestration & Validation
**Goal:** The intelligent brain.
*   **API/Logic:** Connect `POST /content/interview`, hitting raw OpenAI endpoints with Pydantic validation.
*   **Integration:** Complete the End-to-End lifecycle mapping the chat context into the generated Editor post.

## Phase 4: Polish (Sprint 8)

### Sprint 8: Settings, Overrides, & Telemetry
**Goal:** Complete the remaining user configurations.
*   **UI:** "Flash News Override" triggers.
*   **Scraper:** Add the isolated Playwright scrape loop.
