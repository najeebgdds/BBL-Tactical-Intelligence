-- ============================================================
-- 11_create_replacements.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.replacements (
    match_id TEXT,
    innings_number INTEGER,
    over_number INTEGER,
    delivery_in_over INTEGER,
    replacement_type TEXT,
    event_number INTEGER,
    incoming_player TEXT,
    incoming_player_id TEXT,
    outgoing_player TEXT,
    outgoing_player_id TEXT,
    replacement_reason TEXT,
    replacement_team TEXT,
    replacement_role TEXT,
    raw_replacement_json TEXT,

    PRIMARY KEY (
        match_id,
        innings_number,
        over_number,
        delivery_in_over,
        replacement_type,
        event_number
    )
);

