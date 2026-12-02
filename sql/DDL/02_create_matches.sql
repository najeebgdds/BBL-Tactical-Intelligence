-- ============================================================
-- BBL Analytics Project
-- RAW raw.matches
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.matches (
	match_id TEXT PRIMARY KEY,
	source_file TEXT,
	season TEXT,
	match_date DATE,
	match_dates_json TEXT,
	city TEXT,
	venue TEXT,
	match_type TEXT,
	gender TEXT,
	team_type TEXT,
	scheduled_overs INTEGER,
	balls_per_over INTEGER,
	event_name TEXT,
	match_number INTEGER,
	match_stage TEXT,
	team_1 TEXT,
	team_2 TEXT,
	toss_winner TEXT,
	toss_decision TEXT,
	winner TEXT,
	win_by_runs INTEGER,
	win_by_wickets INTEGER,
	outcome_result TEXT,
	outcome_method TEXT,
	eliminator_winner TEXT,
	player_of_match_json TEXT,
	source_created DATE,
	source_revision INTEGER,
	source_data_version TEXT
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
	AND TABLE_NAME = 'matches';
