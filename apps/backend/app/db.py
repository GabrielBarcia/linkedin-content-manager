import os
import asyncpg
from fastapi import Request
from dotenv import load_dotenv

load_dotenv()

# Default configurations using the docker-compose schema pattern
DB_USER = os.getenv("DB_USER", "postgres")
DB_PASS = os.getenv("DB_PASS", "postgres")
DB_HOST = os.getenv("DB_HOST", "db")
DB_NAME = os.getenv("DB_NAME", "postgres")

# Allow overriding the full DSN for tests
DATABASE_URL = os.getenv("DATABASE_URL", f"postgresql://{DB_USER}:{DB_PASS}@{DB_HOST}:5432/{DB_NAME}")

async def create_pool() -> asyncpg.Pool:
    """Create a new asyncpg connection pool."""
    return await asyncpg.create_pool(dsn=DATABASE_URL)

async def get_db(request: Request) -> asyncpg.Pool:
    """Dependency to inject the database pool into routes."""
    return request.app.state.pool
