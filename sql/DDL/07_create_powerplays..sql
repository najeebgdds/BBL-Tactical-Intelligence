-- ============================================================
-- 07_create_powerplays.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.powerplays (
    match_id TEXT,
    innings_number INTEGER,
    powerplay_number INTEGER,
    batting_team TEXT,
    powerplay_type TEXT,
    start_position TEXT,
    end_position TEXT,
    is_super_over BOOLEAN,

    PRIMARY KEY (
        match_id,
        innings_number,
        powerplay_number
    )
);
