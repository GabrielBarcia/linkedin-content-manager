from fastapi import APIRouter, Depends, HTTPException
from typing import Dict, Any
from uuid import UUID
from asyncpg import Pool
from app.db import get_db
from app.models.pipeline import DraftListOut, DraftStatusUpdate

router = APIRouter(prefix="/api/v1/pipeline", tags=["pipeline"])

@router.get("/drafts")
async def get_drafts(db: Pool = Depends(get_db)):
    query = """
        SELECT id, status, title, updated_at as last_updated_at 
        FROM content_drafts 
        ORDER BY updated_at DESC
    """
    rows = await db.fetch(query)
    drafts = []
    for row in rows:
        drafts.append({
            "id": row["id"],
            "status": row["status"],
            "title": row["title"],
            "last_updated_at": row["last_updated_at"]
        })
    return {"drafts": drafts}

@router.put("/drafts/{draft_id}/status")
async def update_draft_status(draft_id: UUID, payload: DraftStatusUpdate, db: Pool = Depends(get_db)):
    query = """
        UPDATE content_drafts 
        SET status = $1 
        WHERE id = $2 
        RETURNING id, status, updated_at
    """
    row = await db.fetchrow(query, payload.new_status, draft_id)
    if not row:
        raise HTTPException(status_code=404, detail="Draft not found")
    
    return {
        "id": row["id"],
        "status": row["status"],
        "updated_at": row["updated_at"]
    }
