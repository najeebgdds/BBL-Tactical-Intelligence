
--  ALTER TABLE raw.innings

ALTER TABLE raw.innings
ALTER COLUMN target_overs TYPE TEXT
USING target_overs::TEXT;

-- Verify after alter command

SELECT column_name, data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'innings'
  AND column_name = 'target_overs';


-- Lets populate the tables now using these 12 new csvs
-- Verify the import

-- (1) Verify raw.matches import

SELECT
    COUNT(*) AS total_matches,
    COUNT(DISTINCT match_id) AS unique_matches,
    COUNT(DISTINCT season) AS total_seasons,
    COUNT(*) FILTER (WHERE winner IS NULL) AS missing_winners
FROM raw.matches;

-- (2) Verify raw.innings import

SELECT
    COUNT(*) AS total_innings,
    COUNT(DISTINCT match_id) AS unique_matches,
    COUNT(*) FILTER (
        WHERE is_super_over = TRUE
    ) AS super_over_innings,
    COUNT(*) FILTER (
        WHERE target_runs IS NOT NULL
    ) AS innings_with_targets,
    SUM(overs_recorded) AS total_overs
FROM raw.innings;


-- (3) Verify raw.deliveries import

SELECT
    COUNT(*) AS total_deliveries,
    COUNT(*) FILTER (
        WHERE is_legal_delivery = TRUE
    ) AS legal_deliveries,
    COUNT(*) FILTER (
        WHERE is_legal_delivery = FALSE
    ) AS illegal_deliveries,
    SUM(wicket_count) AS wicket_events,
    COUNT(*) FILTER (
        WHERE has_review = TRUE
    ) AS review_events,
    COUNT(*) FILTER (
        WHERE has_replacement = TRUE
    ) AS replacement_deliveries
FROM raw.deliveries;



-- (4) Verify raw.wickets import

SELECT
    COUNT(*) AS total_wickets,
    COUNT(DISTINCT wicket_id) AS unique_wickets,
    COUNT(DISTINCT dismissal_type) AS dismissal_types,
    COUNT(*) FILTER (
        WHERE dismissal_type = 'caught'
    ) AS caught_dismissals,
    COUNT(*) FILTER (
        WHERE dismissal_type = 'run out'
    ) AS run_out_dismissals
FROM raw.wickets;


-- (5) raw.Wicket_fielders

SELECT
    COUNT(*) AS total_fielder_involvements,
    COUNT(DISTINCT wicket_id) AS wickets_with_fielders,
    COUNT(DISTINCT fielder_id) AS unique_fielders,
    COUNT(*) FILTER (
        WHERE is_substitute = TRUE
    ) AS substitute_involvements
FROM raw.wicket_fielders;

-- (6) Verify Powerplay import

SELECT
    COUNT(*) AS total_powerplays,
    COUNT(*) FILTER (
        WHERE powerplay_type = 'mandatory'
    ) AS mandatory_powerplays,
    COUNT(*) FILTER (
        WHERE powerplay_type = 'batting'
    ) AS batting_power_surges,
    COUNT(DISTINCT (match_id, innings_number))
        AS innings_with_powerplays
FROM raw.powerplays;


-- (7) Verify raw.players import

SELECT
    COUNT(*) AS total_players,
    COUNT(DISTINCT player_id) AS unique_player_ids,
    COUNT(*) FILTER (
        WHERE seen_in_team_roster = TRUE
    ) AS roster_players,
    COUNT(*) FILTER (
        WHERE seen_in_team_roster = FALSE
    ) AS fielder_only_players
FROM raw.players;


-- (8) Verify raw.match_players import

SELECT
    COUNT(*) AS total_match_players,
    COUNT(DISTINCT match_id) AS unique_matches,
    COUNT(DISTINCT player_id) AS unique_players,
    COUNT(DISTINCT team) AS unique_teams
FROM raw.match_players;


-- (9) Verify raw.reviews import

SELECT
    COUNT(*) AS total_reviews,
    COUNT(DISTINCT match_id) AS matches_with_reviews,
    COUNT(*) FILTER (
        WHERE review_decision = 'struck down'
    ) AS struck_down,
    COUNT(*) FILTER (
        WHERE review_decision = 'upheld'
    ) AS upheld,
    COUNT(*) FILTER (
        WHERE umpires_call = TRUE
    ) AS umpires_call
FROM raw.reviews;



-- (10) Verify raw.replacements import

SELECT
    COUNT(*) AS total_replacements,
    COUNT(*) FILTER (
        WHERE replacement_type = 'match'
    ) AS match_replacements,
    COUNT(*) FILTER (
        WHERE replacement_type = 'role'
    ) AS role_replacements,
    COUNT(DISTINCT match_id) AS matches_with_replacements
FROM raw.replacements;


-- (11) Verify raw.match_officials import

SELECT
    COUNT(*) AS total_official_records,
    COUNT(DISTINCT match_id) AS matches_covered,
    COUNT(DISTINCT official_id) AS unique_officials,
    COUNT(DISTINCT official_role) AS official_roles
FROM raw.match_officials;


-- (12) Verify raw.match_supersubs import

SELECT
    COUNT(*) AS total_supersubs,
    COUNT(DISTINCT match_id) AS matches_with_supersubs,
    COUNT(DISTINCT team) AS teams,
    COUNT(*) FILTER (
        WHERE listed_in_team_roster = TRUE
    ) AS listed_in_roster
FROM raw.match_supersubs;
