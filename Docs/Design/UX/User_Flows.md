# User Flows: LinkedIn Content Engine

## 1. Core Generation Loop (The "Let It Prompt You" Flow)
*This is the primary happy path for generating the 70% evergreen content.*

### 1.1 Happy Path
1. User navigates to the Web GUI Dashboard from `localhost:8501` (or equivalent).
2. User clicks **"Draft New Post"**.
3. System displays the "Pillar Selection" modal (Demystification, Implementation, Limitation).
4. User selects a pillar (e.g., "Implementation").
5. System triggers the **Trending Topic Scraper** (FR 2.5) and displays 3 trending industry headlines, alongside a "Custom Topic" input field.
6. User selects a trending headline or types a custom topic and clicks "Start Interview".
7. System transitions to the **Generator View** (Split-pane).
8. System reads the `Identity_Protocol`, `System_Prompts`, and `Framework_Library` in the background.
9. System AI (Left Pane) outputs 2-3 specific questions aimed at extracting the Founder's proprietary stance on the topic.
10. User dictates or types answers into the chat input and submits.
11. System processes the input and streams the generated, SLAY-formatted post into the Document Editor (Right Pane).
12. User clicks **"Save to Staging"**; System routes user back to Dashboard.

### 1.2 Error / Edge States
* **Edge Case (Minimal Input):** If the User provides a one-word answer to the AI interview, the System throws a soft warning in the chat: *"This is too thin to create 'anti-commodity' content. Please provide a specific example of [Topic]."* System does not generate the draft until satisfied.
* **Edge Case (Brain Unavailable):** If the application cannot read the local `Knowledge_Base/` folder upon clicking "Draft New Post", the System displays a modal: *"Warning: The Brain context directories are missing or unreadable. Posts generated will lack your proprietary tone. Check local folder permissions."*

---

## 2. Flash News Override Flow
*The bypass path for handling breaking news.*

### 2.1 Happy Path
1. User clicks the high-contrast **"Flash News Override"** button on the Dashboard.
2. System bypasses Pillar Selection and Topic Scraping, immediately opening a single full-screen text box.
3. User types or pastes unstructured, rapid thoughts about a breaking industry event.
4. User clicks **"Format for LinkedIn"**.
5. System instantly applies the mobile spacing and SLAY structure, preserving the exact tone of the raw thoughts.
6. System drops the formatted text into the Inline Editor.
7. User clicks **"Approve & Move to Staging"**.

### 2.2 Error / Empty States
* **Empty State:** If the user clicks "Format for LinkedIn" without typing any input, the text box shakes and displays placeholder text: *"You need to tell me what happened first..."*

---

## 3. Staging, Editing, & Approval Flow (The CMS)

### 3.1 Happy Path
1. User accesses the **Staging Board** (Kanban view) from the main navigation.
2. User clicks on a card located in the `Drafts` column.
3. System opens the **Inline Editor** modal.
4. User manually rewrites the opening hook and tweaks numeric data for authenticity.
5. User clicks the **"Sign-Off Strategy Injector"** dropdown and selects "Conversation Starter".
6. System automatically appends the corresponding creator-led closing strategy to the bottom of the post.
7. User clicks **"Mark as Approved"**.
8. System automatically moves the card to the `Approved/Scheduled` column.

### 3.2 Empty States
* **Staging Board Empty:** If no drafts exist, the Kanban board displays a large, centered empty state: *"Your pipeline is completely empty. Consistency is key on LinkedIn. [Draft a Post Now]"*

---

## 4. The Brain Manager ("Configurable Prompts" Flow)

### 4.1 Happy Path
1. User clicks **"Brain Manager"** in the navigation bar.
2. System displays a file-tree on the left and a code/text editor on the right.
3. User expands the `System_Prompts/` directory and selects `interview_prompt.md`.
4. System loads the raw text into the right pane.
5. User edits the system prompt instructions (e.g., changes *"Ask 3 questions"* to *"Ask 5 questions"*).
6. User clicks **"Save Configurations"**.
7. System displays a green toast notification: *"Brain Successfully Updated."*

---
## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-29 | UX Designer | Initial mapping of core behavioral flows spanning Generation, Staging, and Configuration. |
| v1.1 | 2026-04-03 | UX Designer | Replaced legacy Lead Magnet workflows with modern Sign-Off Strategy injection mechanisms. |
