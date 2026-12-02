-- ============================================================
-- 09_create_match_players.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.match_players (
    match_id TEXT,
    season TEXT,
    team TEXT,
    player_id TEXT,
    player_name_in_match TEXT,
    roster_list_position INTEGER,

    PRIMARY KEY (match_id, team, player_id)
);

