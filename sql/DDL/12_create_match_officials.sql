-- ============================================================
-- 12_create_match_officials.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.match_officials (
    match_id TEXT,
    official_role TEXT,
    official_position INTEGER,
    official_name TEXT,
    official_id TEXT,

    PRIMARY KEY (
        match_id,
        official_role,
        official_position
    )
);

