# Product Requirements Document (PRD): LinkedIn Audience & Pipeline Engine

## 1. Product Overview & Vision
* **Product Name:** Styrvik LinkedIn Content Engine (Project Name Placeholder)
* **Vision:** To create a semi-automated, AI-driven content generation and pipeline engine that eliminates the "blank page" problem for B2B executives without sacrificing their unique brand voice. 
* **Elevator Pitch:** A local Web GUI application that curates Styrvik’s deep industry knowledge, proactively interviews the Founder to extract fresh insights, and formats those insights into algorithmically optimized LinkedIn posts. It acts as a dedicated content co-pilot—automating structure and formatting while forcing the human to provide the underlying expertise.

## 2. Business Objectives & Success Metrics (KPIs)
* **Output Consistency:** Generate and stage exactly three high-quality posts per week (maintaining a 70% evergreen / 30% flash news split).
* **Time Efficiency:** Reduce the Founder's total time spent on LinkedIn posting by 80%, capping human involvement to <15 minutes per post (dictation/QA only).
* **Profile Funnel Conversion:** Drive qualified executive inbound (DMs) by establishing irrefutable authority. Success is measured by high-quality profile visits and DMs, not vanity metrics (likes) or rigid PDF downloads.

## 3. User Personas
### Primary User: The Executive (Founder)
* **Goal:** To maintain an inescapable authority presence on LinkedIn to drive B2B consulting sales without wasting 15+ hours a week drafting content.
* **Pain Point:** Generative AI creates obvious, repetitive "slop" that damages reputation.
* **Behavior:** Wants to input rapid thoughts via text or voice to an AI, have the AI handle extreme whitespace styling and SLAY frameworks, and then quickly edit/approve the output natively in a simple dashboard.

## 4. Scope Boundaries
### In-Scope (MVP - V1.0)
* A local containerized Web GUI (designed for future cloud parity).
* A folder-based "Brain" architecture acting as persistent context (Identity, Frameworks, Knowledge Base).
* A conversational engine ("Let It Prompt You") to draft content.
* A Staging/Review dashboard for manual text editing and approval state management.
* High-fidelity markdown/text outputs that the Founder manually pastes into LinkedIn native scheduler.

### Out of Scope (V1.0)
* Direct connection via the official LinkedIn API (deferred to future N8N flow).
* Automated direct messaging / CRM integrations (deferred to V2).
* Native video editing/processing.

---

## 5. Functional Requirements (Features & Modules)

The system is divided into three core functional modules. Below are the prioritized requirements using the MoSCoW method.

### Module 1: The Context Engine ("The Brain")
*The system must continuously draw upon proprietary logic rather than generic LLM weights.*
* **FR 1.1 (P0):** The app must point to a localized directory structure containing text/Markdown files.
* **FR 1.2 (P0):** The directories must be split into `Identity_Protocol` (tone, restrictions), `Framework_Library` (SLAY structures, mobile formatting rules), `Knowledge_Base` (client stories, voice transcripts), and `System_Prompts` (externalized instructions).
* **FR 1.3 (P1):** The Web GUI should have a visible setting / panel showing exactly which files are loaded into the AI's context on any given run, allowing the Founder to override or update them.

### Module 2: The Conversational Generation Engine
*The core drafting pipeline.*
* **FR 2.1 (P0): Content Pillar Selection:** Upon starting a new session, the system must force the user to select 1 of 3 pillars (Demystification, Implementation, Limitation) before proceeding.
* **FR 2.2 (P0): The Interview Prompt ("Let It Prompt You"):** Instead of asking the user "What do you want to write about?", the AI must query the user with 1-3 targeted questions to extract a proprietary stance based on the chosen pillar.
* **FR 2.3 (P0): Flash News Override Mechanism:** A bypass toggle on the main interface for breaking industry news. When activated, the engine must execute the following override sequence:
    1. **Disable Chat:** The standard Left-Pane Conversational Interview interface is disabled and hidden.
    2. **Text Dump Box:** It is replaced by a single, large unstructured input box.
    3. **Direct Compilation:** The user pastes links, raw bullets, or fragmented thoughts. Hitting 'Generate' completely bypasses the FR 2.6 Interview phase, instantly applying the Identity and Framework rules to output a curated post directly to the Editor Canvas.
* **FR 2.4 (P0): Algorithmic Formatting:** The AI MUST output text formatted under 1000 characters, utilizing extreme whitespace (no paragraphs longer than 2 sentences), and adhering strictly to the SLAY (Story, Lesson, Action, You) narrative arc.
* **FR 2.5 (P1): Trending Topic Scraper:** The engine must possess the ability to trigger a web search (via an integrated API like Perplexity, Tavily, or Google Search) to identify current industry news and suggest trending topics to the Founder before initiating the interview process.
* **FR 2.6 (P0): The Data Transformation Sequence:** The pipeline must explicitly handle the transition from raw chat to curated output via a three-step cycle:
    1. **Raw Collection:** AI collects unformatted answers via the chat UI.
    2. **Hidden Compilation:** Upon completion of questions, the engine silently bundles the raw transcript with the selected Framework rules (`slay_framework.md`) and Identity rules (`voice_rules.md`) and submits a hidden compilation prompt to the LLM.
    3. **Canvas Render:** The LLM strips conversational fluff and outputs pure, formatted prose directly to the Editor Canvas on the right side of the GUI.
* **FR 2.7 (P0): Explicit Targeted Context (Anti-Hallucination):** The engine MUST NOT use the entire Knowledge Vault as a generic global context pool. All generation runs must explicitly target **one or more** primary seed documents (e.g., multiple conference notes, a voice transcript, and statistic files) selected by the user. This ensures cross-contamination of unrelated facts is prevented while allowing synthesized posts drawn from specific combinations of raw data.
* **FR 2.8 (P1): Visual Asset Prompt Generation:** To support multi-format content without heavy MVP scope creep, the LLM must automatically append a highly optimized copy-paste image prompt (e.g., tailored for Midjourney/DALL-E) at the bottom of the drafted text. This allows the Founder to quickly generate an aesthetically aligned visual hook alongside the text post.

### Module 3: Staging, Editing, and Knowledge Base Management
*A lightweight Content Management System (CMS) for outputs and inputs.*
* **FR 3.1 (P0): Drafts Dashboard:** All generated outputs are saved to a local database/folder and displayed in a "Drafts" queue.
* **FR 3.2 (P0): Inline Editor:** Clicking a draft opens it in a rich-text or markdown editor. The Founder must be able to natively rewrite hooks, adjust pacing, or inject numerical proof.
* **FR 3.3 (P0): Status State Machine:** Posts must traverse a strict state pipeline: `Draft` ➔ `Approved/Scheduled` ➔ `Archived/Posted`.
* **FR 3.4 (P0): Sign-Off Strategy Injector:** Mimicking top creators (Lara Acosta, Justin Welsh), the Editor must provide 4 flexible closing mechanics that the AI auto-writes to match the post's context: 
    1. **Pure Authority:** No CTA, just a strong closing statement.
    2. **Profile Funnel:** Soft push pointing to the LinkedIn 'Featured' section or Bio.
    3. **Conversation Starter:** A polarizing question to trigger algorithm-boosting comments.
    4. **The "Big Drop":** Occasional "Comment X to receive Y" for massive authority assets.
* **FR 3.5 (P0): Configurable System Prompts:** The raw prompts used to shape the text output must be completely externalized. The Founder must be able to view, edit, and save these master prompts directly within the Web GUI to adjust generation behavior on the fly.
* **FR 3.6 (P0): Knowledge Vault Metadata:** Any insight deposited into the Knowledge Vault must enforce strict metadata tracking to ensure context relevance over time. At minimum, a file must contain: `Title`, `Creation Date`, `Source Type` (e.g., Client Case Study, Voice Note), `Pillar Tags`, and the `Raw Content Body`.
* **FR 3.7 (P1): Local Telemetry Scraper:** The engine must implement an invisible, localized analytics scraper (e.g., Playwright headless browser) leveraging the local machine's session cookies. To strictly maintain account safety, polling must operate on a highly conservative, randomized "long-span" frequency (e.g., maximum once every 24-48 hours per post) to retrieve baseline metrics (Views, Comments, Likes) and sync them to the local database.

---

6. **User Interface (UI) Screen Requirements**
To maintain a clean Web GUI, the frontend must support the following primary views:
1. **The Generator View:** A split-pane interface. Left side: The AI chat interface acting as the interviewer. Right side: The dynamically rendering document actively being drafted by the AI.
2. **The Staging Board (Kanban/List):** A visual breakdown of all posts in the pipeline (`Draft`, `Approved`). Allows easy drag-and-drop or status toggling.
3. **The Knowledge Vault:** A dedicated "live repository" UI allowing the Founder to easily upload, tag, and manage dynamic client stories, statistics, and voice transcripts without touching system code.
4. **Engine Settings (Advanced):** A "set-and-forget" configuration panel for editing the core `Identity_Protocol`, `Framework_Library`, and `System_Prompts`, safely separated from daily content operations.

---

## 7. Non-Functional Requirements
### NFR 1: Performance & Latency
* The conversational UI must utilize streaming LLM responses so the user isn't stuck waiting for long generation times.
* File parsing for the "Brain" must map to LLM context windows efficiently to avoid token limits.

### NFR 2: Portability & Security
* Because executive data (anonymized client notes, raw business thoughts) will be processed, the MVP execution must retain all file storage locally. 
* The system architecture must be completely containerized (e.g., Docker) to allow an immediate subsequent lift-and-shift to a secure cloud server when moving to Phase 4 of the Growth Strategy.

### NFR 3: Usability
* The MVP Web GUI must operate intuitively for a non-engineer. Navigating from starting an interview to approving a draft must require fewer than 4 total clicks.

---

## 8. Future Roadmap (Deferred Scope)
* **V2 API Integration:** Replacing manual copy/paste with a headless browser script or N8N webhook to publish directly onto LinkedIn.
* **V3 Intent Tracking:** Connecting to Sales Navigator to aggregate a list of users who consistently comment on the lead-magnet posts for outbound tracking.
* **Historical Recycling Engine:** Querying the local database for historical High-View posts to spin into reframed frameworks automatically (solving the 'New Content Only' bottleneck).
* **Outbound Commenting Flow:** A structured pre-flight checklist or lightweight CRM to ensure the Founder completes necessary engagement (comments) prior to posting.
* **Automated Media/Carousel Output:** Auto-converting text directly to PDF carousel frames without manual image AI prompting.

---
## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-29 | Product Owner | Initial comprehensive rewrite establishing functional, UI, and non-functional bounds. |
| v1.1 | 2026-03-29 | Product Owner | Added FR 2.5 (Trending Web Scraper) and FR 3.5 (Configurable Prompts). |
| v1.2 | 2026-04-02 | Product Owner | Separated Knowledge Vault (dynamic data) from Engine Settings (static config) in UI requirements. |
| v1.3 | 2026-04-02 | Product Owner | Added Targeted Context Generation to Module 2 to prevent outdated knowledge interference. |
| v1.4 | 2026-04-02 | Product Owner | Deprecated Global Context. Mandated Explicit Targeted Context & Context Recommendation features. |
| v1.5 | 2026-04-02 | Product Owner | Defined mandatory metadata fields for Vault entries (FR 3.6). |
| v1.6 | 2026-04-02 | Product Owner | Updated FR 3.4 to enforce the "Flagship" Lead Magnet strategy, preventing asset-creation burnout. |
| v1.7 | 2026-04-03 | Product Owner | Replaced rigid Lead Magnet logic with "Sign-Off Strategy Injector" based on top creator playbooks (Lara Acosta). |
| v1.8 | 2026-04-03 | Product Owner | Defined the Data Transformation Sequence (FR 2.6) to standardize how rough interviews become curated prose. |
| v1.9 | 2026-04-03 | Product Owner | Expanded FR 2.3 to explicitly define the UI and systemic bypass behaviors of the Flash News Override. |
| v1.10| 2026-04-03 | Product Owner | Established FR 3.7 (Local Telemetry Scraper) enforcing low-frequency headless scraping for analytics. |
| v1.11| 2026-04-03 | Product Owner | Updated FR 2.7 to explicitly mandate support for multi-select Knowledge Vault sources (synthesis grouping). |
| v1.12| 2026-04-03 | Product Owner | Handled Strategic Audit Deviations: Added FR 2.8 (Visual Prompt Generation implementation) and appended Remaining Gaps to Future Roadmap. |
