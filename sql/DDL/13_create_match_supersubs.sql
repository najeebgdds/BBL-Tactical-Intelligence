
-- ============================================================
-- 13_create_match_supersubs.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.match_supersubs (
    match_id TEXT,
    season TEXT,
    team TEXT,
    player_name TEXT,
    player_id TEXT,
    listed_in_team_roster BOOLEAN,

    PRIMARY KEY (match_id, team)
);

