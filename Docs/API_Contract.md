# API Contract Specification
## Styrvik LinkedIn Content Engine

| Field | Value |
|---|---|
| **Version** | 1.0 |
| **Date** | 2026-04-05 |
| **Status** | Approved |
| **Author** | Principal Architect |

---

## 1. Overview

This document specifies the REST API contract between the Next.js Frontend and the FastAPI Python Backend. All heavy orchestration and LLM logic are handled behind these endpoints.

**Base URL**: `http://localhost:8000/api/v1`
**Authorization**: None required for the local MVP (Phase 1-3).
**Content-Type**: `application/json`

### Error Format
All errors return the following standard Pydantic error shape:
```json
{
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Detailed error string",
    "details": [
      {
        "loc": ["body", "field_name"],
        "msg": "Field description error"
      }
    ]
  }
}
```

---

## 2. API Endpoints

### 2.1 Content Generation

#### `POST /content/generate`
Synchronous endpoint to request standard SLAY or Framework-based drafting.

**Request Body:**
```json
{
  "pillar_id": "string",
  "source_filenames": ["string"],
  "model_override": "string | null",
  "temperature": 0.7
}
```

**Response (200 OK):**
*Note: Returns a deeply structured Pydantic object.*
```json
{
  "draft_id": "uuid",
  "title": "string",
  "hook": "string",
  "body": "string",
  "call_to_action": "string",
  "raw_markdown": "string",
  "token_usage": {
    "prompt_tokens": 0,
    "completion_tokens": 0
  }
}
```

---

#### `POST /content/interview/start`
Initiates an active Question/Answer loop for the system to interview the user dynamically based on a required strategy.

**Request Body:**
```json
{
  "target_type": "string (e.g. 'case_study', 'hot_take')"
}
```

**Response (200 OK):**
```json
{
  "session_id": "uuid",
  "question": "string"
}
```

---

#### `POST /content/interview/reply`
Submits a user's answer into the active interview session, which either generates a new question or finalizes the draft if enough context is gathered.

**Request Body:**
```json
{
  "session_id": "uuid",
  "answer": "string"
}
```

**Response (200 OK):**
```json
{
  "status": "string ('continue' | 'completed')",
  "next_question": "string | null",
  "generated_draft_id": "uuid | null"
}
```

---

### 2.2 Pipeline Management

#### `GET /pipeline/drafts`
Retrieves all generated content drafts on the Kanban board.

**Response (200 OK):**
```json
{
  "drafts": [
    {
      "id": "uuid",
      "status": "string ('Draft', 'Review', 'Scheduled', 'Posted')",
      "title": "string",
      "last_updated_at": "datetime"
    }
  ]
}
```

---

#### `PUT /pipeline/drafts/{id}/status`
Updates the Kanban lane of a specific draft.

**Request Body:**
```json
{
  "new_status": "string ('Draft', 'Review', 'Scheduled', 'Posted')"
}
```

**Response (200 OK):**
```json
{
  "id": "uuid",
  "status": "string",
  "updated_at": "datetime"
}
```

---

### 2.3 Vault Operations

#### `POST /vault/sources`
Manually queues a new text block or transcript into the database metadata layer for future LLM reference.

**Request Body:**
```json
{
  "title": "string",
  "content_string": "string",
  "tags": ["string"]
}
```

**Response (201 Created):**
```json
{
  "source_id": "uuid",
  "status": "string ('indexed')"
}
```

## Document Control

| Version | Date | Author | Description |
| :--- | :--- | :--- | :--- |
| v1.0 | 2026-04-05 | Principal Architect | Initial REST specification bridging Next.js to FastAPI. |
