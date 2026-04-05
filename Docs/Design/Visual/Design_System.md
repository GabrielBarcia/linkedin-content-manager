# Design System: Styrvik Content Engine

## 1. Brand Identity & Visual Strategy
### The "Digital Executive" Aesthetic
The overarching visual goal for Styrvik is to communicate undeniable authority, high-ticket consulting value, and state-of-the-art AI integration. The aesthetic avoids playful "startup" illustrations and defaults to a sleek, high-contrast, data-dense interface. It employs a premium dark-mode-first environment to reduce eye strain during intensive writing sessions.

## 2. Global Tokens

### Typography
We exclusively use modern, highly legible sans-serif typefaces to project clarity and structure.
*   **Primary Font (Headers & System UI):** `Inter` (Sans-serif) - Clean, utilitarian, and perfectly suited for dense dashboards.
*   **Secondary Font (The Content Editor):** `Merriweather` or `Georgia` (Serif) - To simulate the reading experience of a published article, the actual text editor uses a premium serif font to contrast with the system UI.
*   **Monospace (Code & Raw Inputs):** `JetBrains Mono` - Used exclusively in the "Brain Manager" when editing raw Markdown or System Prompts.

### Color Palette
A stark, high-contrast dark theme.
*   **Background (Base):** `bg-slate-900` (#0F172A)
*   **Surface (Cards/Modals):** `bg-slate-800` (#1E293B)
*   **Surface (Elevated/Hover):** `bg-slate-700` (#334155)
*   **Primary Accent (The AI Core):** `text-indigo-500` / `bg-indigo-600` (#4F46E5) - Used for primary actions like "Generate" or the AI's chat bubbles.
*   **Success (Approved):** `text-emerald-400` / `bg-emerald-500` (#10B981) - Used for the Kanban board and successful saves.
*   **Warning/Flash News (Alert):** `text-amber-500` / `bg-amber-500` (#F59E0B) - Reserved exclusively for the Flash News override button.
*   **Text (Primary):** `text-slate-100` (#F1F5F9)
*   **Text (Muted):** `text-slate-400` (#94A3B8)

### Spacing & Layout
*   **App Shell Padding:** `p-6` or `p-8` for breathing room around the main layout.
*   **Component Rounding:** `rounded-lg` or `rounded-xl`. Hard corners feel too aggressive; soft corners (lg/xl) paired with dark mode feel premium.
*   **Borders:** Subtle outlines using `border-slate-700` to separate panes without heavy visual noise.

## 3. Component Library Constraints

### Buttons
*   **Primary:** `bg-indigo-600 hover:bg-indigo-500 text-white font-medium rounded-lg px-4 py-2 transition-colors`
*   **Secondary:** `bg-slate-700 hover:bg-slate-600 border border-slate-600 text-slate-200 rounded-lg px-4 py-2 transition-colors`
*   **Destructive/Immediate (Flash News):** `bg-amber-600 hover:bg-amber-500 text-white font-bold rounded-lg px-4 py-2 transition-colors shadow-lg shadow-amber-500/20`

### The Split-Pane Generator (Module 2)
The UI revolves around a horizontal visual split. 
*   **Left Pane (Interviewer):** Distinctively "chattier". The AI's questions use a subtle indigo background to imply machine intelligence.
*   **Right Pane (The Canvas):** Stark, distraction-free. The background is slightly darker than the chat pane to focus the eye entirely on the drafted text.

### The Staging Board (Kanban)
*   Columns are vertically rigid, utilizing subtle scrolling. 
*   Cards display a title snippet, the date drafted, and an indicator bar showing if the Lead Magnet CTA has been injected.

---
## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-03-29 | Visual Designer | Initial creation of the dark-mode aesthetic, typography hierarchy, and Tailwind token system. |
