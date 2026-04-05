import pytest
from httpx import AsyncClient, ASGITransport
import uuid
from app.main import app
from app.db import get_db

class MockPool:
    async def fetch(self, query):
        return [
            {
                "id": uuid.uuid4(),
                "status": "Draft",
                "title": "Test Draft",
                "last_updated_at": "2026-04-06T00:00:00Z"
            }
        ]
    
    async def fetchrow(self, query, new_status, doc_id):
        return {
            "id": doc_id,
            "status": new_status,
            "updated_at": "2026-04-06T00:00:00Z"
        }

async def override_get_db():
    return MockPool()

app.dependency_overrides[get_db] = override_get_db

@pytest.mark.asyncio
async def test_get_pipeline_drafts():
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.get("/api/v1/pipeline/drafts")
        assert response.status_code == 200
        data = response.json()
        assert "drafts" in data
        assert len(data["drafts"]) == 1
        assert data["drafts"][0]["title"] == "Test Draft"

@pytest.mark.asyncio
async def test_put_pipeline_drafts_status():
    transport = ASGITransport(app=app)
    target_id = str(uuid.uuid4())
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        response = await client.put(
            f"/api/v1/pipeline/drafts/{target_id}/status",
            json={"new_status": "Review"}
        )
        assert response.status_code == 200
        data = response.json()
        assert data["id"] == target_id
        assert data["status"] == "Review"
