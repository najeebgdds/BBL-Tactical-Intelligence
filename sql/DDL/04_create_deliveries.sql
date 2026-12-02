-- ============================================================
-- BBL Analytics Project
-- RAW raw.deliveries
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.deliveries (
	
	match_id TEXT,
	innings_number INTEGER,
	over_number INTEGER,
	delivery_in_over INTEGER,
	delivery_in_innings INTEGER,
	actual_delivery TEXT,
	batter TEXT,
	batter_id TEXT,
	bowler TEXT,
	bowler_id TEXT,
	non_striker TEXT,
	non_striker_id TEXT,
	batter_runs INTEGER,
	extras_runs INTEGER,
	total_runs INTEGER,
	wides INTEGER,
	noballs INTEGER,
	byes INTEGER,
	legbyes INTEGER,
	non_boundary BOOLEAN,
	is_legal_delivery BOOLEAN,
	wicket_count INTEGER,
	has_review BOOLEAN,
	has_replacement BOOLEAN,
	raw_delivery_json TEXT,
	
	PRIMARY KEY (
	    match_id,
	    innings_number,
	    over_number,
	    delivery_in_over
	)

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
	AND TABLE_NAME = 'deliveries';