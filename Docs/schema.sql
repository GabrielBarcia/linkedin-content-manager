-- Styrvik LinkedIn Content Engine - PostgreSQL Schema
-- Version: 1.0
-- Target: PostgreSQL 15+ 
-- Execution Context: Executed on the local `db` Docker container initialization.

-- Ensure UUID extension is available (built-in for pg 13+)
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-------------------------------------------------------------------------------
-- 1. ENUMS
-------------------------------------------------------------------------------
CREATE TYPE pipeline_status AS ENUM (
    'Draft',
    'Review',
    'Scheduled',
    'Posted'
);

-------------------------------------------------------------------------------
-- 2. TABLES
-------------------------------------------------------------------------------

-- 2.1 Knowledge Sources Metadata
-- Tracks files mounted from the local VS Code /Knowledge_Vault to avoid full rescans.
CREATE TABLE knowledge_sources (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    filename VARCHAR(255) NOT NULL UNIQUE,
    title VARCHAR(255) NOT NULL,
    tags TEXT[] DEFAULT '{}',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    last_indexed_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.2 Content Drafts (Pipeline)
-- Central entity holding generated texts and their current Kanban lane.
CREATE TABLE content_drafts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    title VARCHAR(255) NOT NULL,
    status pipeline_status DEFAULT 'Draft',
    -- Segmented SLAY Outputs
    formatted_hook TEXT,
    formatted_body TEXT,
    formatted_cta TEXT,
    raw_markdown TEXT NOT NULL,
    -- Tracing / Audit Metadata
    prompt_tokens_used INTEGER DEFAULT 0,
    completion_tokens_used INTEGER DEFAULT 0,
    model_used VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- 2.3 System Settings
-- Overrides for base identity and tone constraints.
CREATE TABLE system_settings (
    key VARCHAR(100) PRIMARY KEY,
    value TEXT NOT NULL,
    description TEXT,
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-------------------------------------------------------------------------------
-- 3. TRIGGERS
-------------------------------------------------------------------------------

-- Trigger function to auto-update 'updated_at' columns on row updates.
CREATE OR REPLACE FUNCTION update_modified_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply triggers
CREATE TRIGGER update_content_drafts_modtime
    BEFORE UPDATE ON content_drafts
    FOR EACH ROW
    EXECUTE FUNCTION update_modified_column();

CREATE TRIGGER update_system_settings_modtime
    BEFORE UPDATE ON system_settings
    FOR EACH ROW
    EXECUTE FUNCTION update_modified_column();

-------------------------------------------------------------------------------
-- 4. INITIAL SEED DATA
-------------------------------------------------------------------------------
INSERT INTO system_settings (key, value, description)
VALUES 
    ('default_model', 'claude-3-5-sonnet-latest', 'The default LLM model to query.'),
    ('default_tone_override', 'Executive, highly analytical, avoiding hype words.', 'Standard tone bounds for formatting.'),
    ('temperature', '0.7', 'Default temperature for generation.');
