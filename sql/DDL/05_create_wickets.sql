-- ============================================================
-- 05_create_wickets.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.wickets (
    wicket_id TEXT PRIMARY KEY,
    match_id TEXT,
    innings_number INTEGER,
    over_number INTEGER,
    delivery_in_over INTEGER,
    wicket_number INTEGER,
    dismissal_type TEXT,
    player_out TEXT,
    player_out_id TEXT,
    bowler TEXT,
    bowler_id TEXT,
    fielder_count INTEGER
);


--Verify the table

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'raw'
ORDER BY table_name;	

-- Counter as additional verification

SELECT COUNT(*) AS TOTAL_COLS
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'raw'
	AND TABLE_NAME = 'wickets';