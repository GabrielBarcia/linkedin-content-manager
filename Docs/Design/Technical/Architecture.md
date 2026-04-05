# Architecture Specification
## Styrvik LinkedIn Content Engine

| Field | Value |
|---|---|
| **Version** | 1.0 |
| **Date** | 2026-04-05 |
| **Status** | Approved |
| **Author** | Principal Architect |
| **Input** | PRD v1.12, Design_System.md |

---

## 1. Tech Stack

### 1.1 Selected Stack

| Layer | Technology | Version |
|---|---|---|
| **Frontend Framework** | Next.js (App Router) | 15 |
| **Frontend Language** | TypeScript | 5 |
| **UI Library** | React | 19 |
| **CSS Methodology** | TailwindCSS + Custom CSS Variables | latest stable |
| **Backend Framework** | FastAPI (Python) | latest stable |
| **Backend Language** | Python | 3.12 |
| **AI Integration** | Raw OpenAI & Anthropic SDKs | latest stable |
| **Output Validation** | Pydantic | V2 |
| **Database** | PostgreSQL | 15 (pre-installed locally) |
| **Database Driver** | asyncpg | latest stable |
| **Backend Testing** | pytest | latest stable |
| **Frontend Testing** | Vitest + @testing-library/react + happy-dom | latest stable |
| **E2E Automation** | Playwright (Python for Telemetry, TS for tests) | Deferred for Tests / Installed for Scraper |

### 1.2 Stack Evaluation

The PRD mandates a decoupled, robust local system capable of high-level AI text logic, rigid validation, and external UI handling. This leads to the splitting of our application into two robust systems working in tandem.

**Python + FastAPI + Pydantic (The Backend)**
We explicitly decouple the AI logic from the frontend UI framework. Python is the premier language for AI orchestration and Playwright scraping. 
1. **Avoiding Abstractions:** We strictly forbid using LangChain or similar opaque orchestration layers. LLM APIs change rapidly, and wrapping them in opaque libraries obscures prompt control and makes debugging hallucination impossible. We utilize raw SDK calls (`openai`, `anthropic`).
2. **Deterministic Schemas:** We lean aggressively on `Pydantic` to enforce structured JSON output natively required from the AI models. FastAPI utilizes these exact same Pydantic schemas for the web server REST endpoints, providing single-source validation.
3. **Async I/O:** Using FastAPI with `@app.get` combined with the `asyncpg` PostgreSQL driver ensures that while standard REST requests block, long-running LLM generation and scraping jobs can efficiently yield the event loop.

**Next.js + TailwindCSS (The Frontend)**
1. **Single Process Serving:** Next.js provides a robust single-process development environment.
2. **Server-Side API Routes vs FastAPI:** Next.js Server Actions or internal API Routes are only used as proxy layers or for UI-specific state handling. All heavy-lifting logic is done by the Python FastAPI server. The Next.js frontend calls the FastAPI backend exactly as it would call an external 3rd party API.
3. **TailwindCSS Integration:** Native integration aligns with the existing V1 visual UI prototypes, ensuring clean glassmorphism and the dark aurora theme can be cleanly ported to React components.

**PostgreSQL (Database)**
PostgreSQL is chosen over SQLite because it's available locally and significantly de-risks the future transition to managed Google Cloud SQL (Phase 4).
We choose to use `asyncpg` executing raw parameterized SQL rather than relying on heavy ORMs like SQLAlchemy. At this scale, raw SQL keeps the database queries transparent, simple, and eliminates abstraction friction.

---

## 2. Folder and File Structure

The project root separates the backend and frontend into completely isolated, independent modules.

```
/
  /apps
    /backend                        ← FastAPI Python Application
      /app
      /api                        ← FastAPI Route Routers
        requirements.py
        solutions.py
        pipeline.py
        knowledge.py
      /core                       ← Core Configuration & Logic
        config.py                 ← Loads environments safely
        prompts.py                ← Single source of truth for base AI directives
      /services                   ← Pure business logic separated from API routes
        llm_orchestrator.py       ← Connects to underlying OpenAI/Anthropic APIs
        scraper.py                ← Playwright headless automation jobs
      /db
        connection.py             ← asyncpg database pool connection logic
      /models
        domain.py                 ← Pydantic schemas shared across API and LLM output
    tests/                        ← Pytest root directory
      test_pipeline_api.py
      test_llm_validation.py
    requirements.txt
    run.py                        ← Uvicorn server entrypoint

    /frontend                       ← Next.js Application
      /src
      /app
        layout.tsx
        page.tsx                  ← Main Dashboard Route
        /pipeline
          page.tsx
        /vault
          page.tsx
      /components
        /common                   ← Shared UI elements
          Button.tsx
          Card.tsx
        /dashboard                ← Feature-specific composites
          GenerationPanel.tsx
          PipelineBoard.tsx
      /hooks
        usePipeline.ts            ← React hooks to manage fetch states against FastAPI
      /lib
        api_client.ts             ← Fetch wrapper configured to reach FastAPI
    package.json
    next.config.ts
    tsconfig.json

  /Docs                           ← Permanent Documentation (See DOCUMENT_TAXONOMY.md)
  docker-compose.yml              ← Local Orchestration
  README.md
```

### 2.1 Key Structural Decisions

**Boundary Enforcement:**
The frontend code (`/apps/frontend`) has no access to the Python code (`/apps/backend`). They can only communicate via localhost HTTP requests. This strictly models production microservices.

**Services Layer Isolation:**
FastAPI route functions within `/apps/backend/app/api` must primarily handle inbound parsing, pass execution directly to `/apps/backend/app/services`, and return a standard HTTP response. The route function is not the place to embed a 50-line LLM prompt API call—that belongs in `llm_orchestrator.py`. This ensures we can independently test LLM logic without simulating HTTP requests.

---

## 3. API Design Strategy

The system operates under a rigid REST contract spanning the Next.js frontend and FastAPI backend.

All endpoints exported by FastAPI sit under `/api/v1/`.

**Contract Enforcement:**
See `Docs/API_Contract.md` for the exact endpoint specifications. These specifications dictate precise JSON output shapes. Next.js components rely on these exact JSON shapes, meaning that any change to a Pydantic model returning an API response in FastAPI must be strictly backwards compatible or explicitly updated in the React types.

---

## 4. Database Schema Strategy

Data persistence revolves around the content generation pipeline and knowledge sources.

See `Docs/schema.sql` for the complete target PostgreSQL DDL implementation. 

### Entity Summary
*   **`content_drafts`**: Stores the output of the LLMs and tracks its position in the Kanban pipeline (Draft, Review, Scheduled, Posted).
*   **`knowledge_sources`**: While raw text is heavily utilized on the `.md` mount layer, the database stores metadata and classifications mapping specific file paths to specific Client Pillars or frameworks.
*   **`generation_jobs`**: Audits and stores the history of raw LLM requests and token usages to identify prompt efficiency and errors over time.

---

## 5. Deployment and Environment Strategy

### 5.1 Local Execution via Docker Compose

To run the whole system consistently on the local system without environment drift, `docker-compose.yml` ties the frontend, backend, and PostgreSQL database together.

```bash
docker-compose up --build
```
This single command spins up:
1. `db`: PostgreSQL 15 container initialized with the SQL scripts in `Docs/schema.sql`.
2. `backend`: Uvicorn executing the FastAPI application (Bound to `0.0.0.0:8000`).
3. `frontend`: Next.js development server (Bound to `0.0.0.0:4001`).

### 5.2 Port Assignments and Environment Routing
To strictly isolate environments and prevent local port clashing, the following routing map is enforced on the host machine:
*   **Port 4100:** Production Application Server (Next.js PROD build)
*   **Port 4001:** Development Application Server (Next.js DEV build)
*   **Port 4010:** MCP Bridge Server (Handling external agent tooling communication)
*   *Internal Backend (`8000`) and Database (`5432`) utilize Docker network proxies.*

### 5.3 Environment Variables Isolation (.env)

API keys (OpenAI, Anthropic) and database connection strings are rigorously separated out.
*   `.env` (not committed) provides the keys directly into the backend container.
*   The `.gitignore` strictly ignores `.env`.

### 5.4 Knowledge Vault Data Mounting

The `Knowledge_Vault/` directory on the host machine containing local markdown files is volume-mounted directly into the `backend` Docker container. The Python application accesses the files securely over the volume. This fulfills the requirement that files can be updated locally out-of-band by the user in VS Code and become instantly available to the Content Engine backend.

### 5.5 Transition to Cloud Run (Phase 4)

When advancing to Phase 4 (Cloud Deployment):
1. The Next.js and FastAPI Docker images push perfectly to Google Artifact Registry.
2. Google Cloud Run executes the exact same stateless images exposing HTTP ports.
3. The database URL connects to managed Google Cloud SQL via VPC connector instead of the local dockerized DB instances.
4. The volume mount transitions from a local disk mount to Google Cloud Storage FUSE.

No structural code requires altering to shift from local to cloud servers.

### 5.6 Git and Branching Strategy (Dev vs Prod Separation)
To ensure production can be built and deployed reliably even when development is actively midway through a sprint:

1. **`main` Branch (Production Strict):** The `main` branch represents the stable production environment. Code is only ever merged into `main` when a Sprint passes QA and is fully approved by the user. 
2. **Feature Branching (Development):** All active sprint development occurs on isolated branches (e.g., `feat/sprint-1` or `dev`). The Docker containers are built and run against the code currently checked out on the developer's machine.
3. **Rebuilding Prod During a Sprint:** If you are halfway through a Sprint in your `dev` branch and suddenly need to rebuild or patch production, you simply run `git checkout main`. Your entire local file system immediately reflects the stable production code, hiding all unfinished sprint work. You can rebuild the production Docker containers, push to the cloud, and then seamlessly return to your unfinished sprint by running `git checkout dev`.

### 5.7 Repository Initialization Strategy
Because the remote GitHub repository is not yet created, we will initialize the source control locally (`git init`). Before the first commit is made, the `.gitignore` policy will be rigidly established to forbid `.env` secrets, PostgreSQL data mounts, and the `Knowledge_Vault/` files from ever entering source control history.

---

## 6. Testing Strategy

### 6.1 Philosophy
The decoupled environment splits the risk profile into specific layers:
| Layer | Risk | Approach |
|---|---|---|
| Backend API | High — Complex Prompt Engineering & Pydantic Parsing | Integration & Unit tests mimicking LLM stubs via `pytest` |
| Frontend Components | Medium — UI State mismatches & Pipeline drags | View & state tests via Vitest scoped to behavior changes |
| E2E | Low — Handled locally for MVP | Deferred |

### 6.2 Backend Testing (pytest)

The Python API leverages `pytest`. 
A specialized `test_db` instance is constructed before testing runs to ensure that any mock saves to standard DB commands behave correctly.
LLM integrations should heavily mock responses using standard JSON return types to prevent consuming expensive tokens during standard CI/local testing runs.

### 6.3 Frontend Testing (Vitest)

We integrate Vitest utilizing `happy-dom` to rapidly execute React assertions. We choose `happy-dom` over `jsdom` due to lighter memory thresholds and improved performance against Next.js 15.

Scope the tests strictly against functional requirements:
*   State assertions on generation triggers.
*   Pipeline sorting logic in frontend caches.

### 6.4 E2E (Playwright)

Next.js tests against Playwright TS are explicitly deferred. 
Playwright is utilized solely by the backend in Python via `playwright-python` for data gathering and execution bots, not for application E2E coverage within the MVP phase.

---

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-05 | Principal Architect | Initial complete architecture specification aligned with exact PRD inputs, defining separated Next.js/FastAPI implementation boundaries, PostgreSQL models, Docker rollout, and Testing environments. |
