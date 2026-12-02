-- ============================================================
-- 08_create_players.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.players (
    player_id TEXT PRIMARY KEY,
    player_name TEXT,
    name_variants_json TEXT,
    seen_in_team_roster BOOLEAN
);

