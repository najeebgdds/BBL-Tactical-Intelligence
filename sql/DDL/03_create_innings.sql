-- ============================================================
-- BBL Analytics Project
-- RAW raw.innings
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.innings  (

	match_id TEXT,
	innings_number INTEGER,
	batting_team TEXT,
	bowling_team TEXT,
	is_super_over BOOLEAN,
	target_runs INTEGER,
	target_overs TEXT,
	overs_recorded INTEGER,
	powerplay_periods INTEGER,
	penalty_runs_pre INTEGER,
	penalty_runs_post INTEGER,
	miscounted_overs_json TEXT,
	
	PRIMARY KEY (match_id, innings_number)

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
	AND TABLE_NAME = 'innings';
