from contextlib import asynccontextmanager
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from .db import create_pool

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Startup
    app.state.pool = await create_pool()
    yield
    # Shutdown
    await app.state.pool.close()

app = FastAPI(title="Styrvik Engine API", lifespan=lifespan)

# Configure CORS for local Next.js instance
app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:4001", "http://localhost:3000"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

from .routers import pipeline

app.include_router(pipeline.router)

@app.get("/api/v1/ping")
async def ping():
    return {"status": "ok", "message": "FastAPI engine is online"}
