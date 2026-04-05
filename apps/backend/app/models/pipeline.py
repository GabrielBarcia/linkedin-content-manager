from enum import Enum
from pydantic import BaseModel
from typing import Optional
from datetime import datetime
from uuid import UUID

class PipelineStatus(str, Enum):
    Draft = "Draft"
    Review = "Review"
    Scheduled = "Scheduled"
    Posted = "Posted"

class TokenUsage(BaseModel):
    prompt_tokens: int
    completion_tokens: int

class DraftOut(BaseModel):
    draft_id: UUID
    title: str
    hook: Optional[str] = None
    body: Optional[str] = None
    call_to_action: Optional[str] = None
    raw_markdown: str
    status: PipelineStatus
    token_usage: TokenUsage

class DraftStatusUpdate(BaseModel):
    new_status: PipelineStatus

class DraftListOut(BaseModel):
    drafts: list[dict]
