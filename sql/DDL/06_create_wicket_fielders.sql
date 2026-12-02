-- ============================================================
-- 06_create_wicket_fielders.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.wicket_fielders (
    wicket_id TEXT,
    fielder_number INTEGER,
    fielder_name TEXT,
    fielder_id TEXT,
    is_substitute BOOLEAN,

    PRIMARY KEY (wicket_id, fielder_number)
);

