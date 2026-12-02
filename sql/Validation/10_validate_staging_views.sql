
-- ============================================================
-- BBL CRICKET ANALYTICS
-- MASTER STAGING VALIDATION
-- ============================================================
-- File: 10_validate_staging_views.sql
-- Database: bbl_analytics_db
--
-- Source: Cricsheet BBL JSON
-- Seasons: 2011/12 - 2025/26
--
-- PURPOSE:
-- 1. Validate all 12 staging views
-- 2. Compare raw and staging row counts
-- 3. Verify unique staging record keys
-- 4. Validate essential derived cricket metrics
--
-- READ ONLY - No database modifications
-- ============================================================


-- ============================================================
-- CHECK 1: ALL 12 STAGING VIEWS
-- ============================================================

WITH checks AS (

    -- 01: MATCHES
    SELECT
        '01_matches' AS table_name,
        662 AS expected_rows,
        (SELECT COUNT(*) FROM raw.matches) AS raw_rows,
        (SELECT COUNT(*) FROM staging.stg_matches)
            AS staging_rows,
        (SELECT COUNT(DISTINCT match_id)
         FROM staging.stg_matches) AS unique_keys

    UNION ALL

    -- 02: INNINGS
    SELECT
        '02_innings',
        1326,
        (SELECT COUNT(*) FROM raw.innings),
        (SELECT COUNT(*) FROM staging.stg_innings),
        (SELECT COUNT(DISTINCT (
            match_id, innings_number
        )) FROM staging.stg_innings)

    UNION ALL

    -- 03: DELIVERIES
    SELECT
        '03_deliveries',
        153250,
        (SELECT COUNT(*) FROM raw.deliveries),
        (SELECT COUNT(*) FROM staging.stg_deliveries),
        (SELECT COUNT(DISTINCT (
            match_id,
            innings_number,
            over_number,
            delivery_in_over
        )) FROM staging.stg_deliveries)

    UNION ALL

    -- 04: WICKETS
    SELECT
        '04_wickets',
        8203,
        (SELECT COUNT(*) FROM raw.wickets),
        (SELECT COUNT(*) FROM staging.stg_wickets),
        (SELECT COUNT(DISTINCT wicket_id)
         FROM staging.stg_wickets)

    UNION ALL

    -- 05: WICKET FIELDERS
    SELECT
        '05_wicket_fielders',
        6161,
        (SELECT COUNT(*) FROM raw.wicket_fielders),
        (SELECT COUNT(*) FROM staging.stg_wicket_fielders),
        (SELECT COUNT(DISTINCT (
            wicket_id, fielder_number
        )) FROM staging.stg_wicket_fielders)

    UNION ALL

    -- 06: PLAYERS
    SELECT
        '06_players',
        534,
        (SELECT COUNT(*) FROM raw.players),
        (SELECT COUNT(*) FROM staging.stg_players),
        (SELECT COUNT(DISTINCT player_id)
         FROM staging.stg_players)

    UNION ALL

    -- 07: MATCH PLAYERS
    SELECT
        '07_match_players',
        14613,
        (SELECT COUNT(*) FROM raw.match_players),
        (SELECT COUNT(*) FROM staging.stg_match_players),
        (SELECT COUNT(DISTINCT (
            match_id, team, player_id
        )) FROM staging.stg_match_players)

    UNION ALL

    -- 08: POWERPLAYS
    SELECT
        '08_powerplays',
        1892,
        (SELECT COUNT(*) FROM raw.powerplays),
        (SELECT COUNT(*) FROM staging.stg_powerplays),
        (SELECT COUNT(DISTINCT (
            match_id, innings_number, powerplay_number
        )) FROM staging.stg_powerplays)

    UNION ALL

    -- 09: REVIEWS
    SELECT
        '09_reviews',
        205,
        (SELECT COUNT(*) FROM raw.reviews),
        (SELECT COUNT(*) FROM staging.stg_reviews),
        (SELECT COUNT(DISTINCT (
            match_id, innings_number,
            over_number, delivery_in_over
        )) FROM staging.stg_reviews)

    UNION ALL

    -- 10: REPLACEMENTS
    SELECT
        '10_replacements',
        76,
        (SELECT COUNT(*) FROM raw.replacements),
        (SELECT COUNT(*) FROM staging.stg_replacements),
        (SELECT COUNT(DISTINCT (
            match_id, innings_number,
            over_number, delivery_in_over,
            replacement_type, event_number
        )) FROM staging.stg_replacements)

    UNION ALL

    -- 11: MATCH OFFICIALS
    SELECT
        '11_match_officials',
        3232,
        (SELECT COUNT(*) FROM raw.match_officials),
        (SELECT COUNT(*) FROM staging.stg_match_officials),
        (SELECT COUNT(DISTINCT (
            match_id, official_role, official_position
        )) FROM staging.stg_match_officials)

    UNION ALL

    -- 12: MATCH SUPERSUBS
    SELECT
        '12_match_supersubs',
        42,
        (SELECT COUNT(*) FROM raw.match_supersubs),
        (SELECT COUNT(*) FROM staging.stg_match_supersubs),
        (SELECT COUNT(DISTINCT (
            match_id, team
        )) FROM staging.stg_match_supersubs)
)

SELECT
    table_name,
    expected_rows,
    raw_rows,
    staging_rows,
    unique_keys,

    CASE
        WHEN expected_rows = raw_rows
         AND expected_rows = staging_rows
         AND expected_rows = unique_keys
        THEN 'PASS'
        ELSE 'FAIL'
    END AS status

FROM checks

ORDER BY table_name;


-- ============================================================
-- CHECK 2: CRICKET BUSINESS-RULE VALIDATION
-- ============================================================
-- BBL CRICKET ANALYTICS
-- CHECK 2: CRICKET BUSINESS-RULE VALIDATION
-- File: 10_validate_staging_views.sql
--
-- Corrected run-out share precision issue.
-- READ ONLY - No database modifications.
-- ============================================================

WITH metrics AS (

    -- 01: MATCHES
    SELECT
        'Matches: final winners' AS metric,
        651::NUMERIC AS expected,
        COUNT(*) FILTER (
            WHERE final_winner IS NOT NULL
        )::NUMERIC AS actual
    FROM staging.stg_matches

    UNION ALL

    -- 02: INNINGS
    SELECT
        'Innings: target balls populated',
        656,
        COUNT(target_balls)
    FROM staging.stg_innings

    UNION ALL

    -- 03: DELIVERIES
    SELECT
        'Deliveries: legal balls',
        148259,
        SUM(legal_ball_flag)
    FROM staging.stg_deliveries

    UNION ALL

    -- 04: WICKETS
    SELECT
        'Wickets: team wickets',
        8186,
        COUNT(*) FILTER (
            WHERE is_team_wicket
        )
    FROM staging.stg_wickets

    UNION ALL

    -- 05: WICKET FIELDERS
    SELECT
        'Fielders: allocated run-out shares',
        374,
        ROUND(
            COALESCE(SUM(run_out_share), 0),
            2
        )
    FROM staging.stg_wicket_fielders

    UNION ALL

    -- 06: PLAYERS
    SELECT
        'Players: fielder-only players',
        3,
        COUNT(*) FILTER (
            WHERE is_fielder_only
        )
    FROM staging.stg_players

    UNION ALL

    -- 07: MATCH PLAYERS
    SELECT
        'Match players: unique players',
        531,
        COUNT(DISTINCT player_id)
    FROM staging.stg_match_players

    UNION ALL

    -- 08: POWERPLAYS
    SELECT
        'Powerplays: batting Power Surges',
        574,
        COUNT(*) FILTER (
            WHERE is_batting_powerplay
        )
    FROM staging.stg_powerplays

    UNION ALL

    -- 09: REVIEWS
    SELECT
        'Reviews: umpires call',
        32,
        COUNT(*) FILTER (
            WHERE is_umpires_call
        )
    FROM staging.stg_reviews

    UNION ALL

    -- 10: REPLACEMENTS
    SELECT
        'Replacements: match replacements',
        49,
        COUNT(*) FILTER (
            WHERE is_match_replacement
        )
    FROM staging.stg_replacements

    UNION ALL

    -- 11: MATCH OFFICIALS
    SELECT
        'Officials: unique officials',
        107,
        COUNT(DISTINCT official_id)
    FROM staging.stg_match_officials

    UNION ALL

    -- 12: MATCH SUPERSUBS
    SELECT
        'Supersubs: roster-listed records',
        42,
        COUNT(*) FILTER (
            WHERE is_roster_player
        )
    FROM staging.stg_match_supersubs
)

SELECT
    metric,
    expected,
    actual,

    CASE
        WHEN actual = expected THEN 'PASS'
        ELSE 'FAIL'
    END AS status

FROM metrics

ORDER BY metric;

-- ============================================================
-- EXPECTED RESULT: 12 PASS
-- ============================================================


-- ============================================================
-- VALIDATION SCOPE AND LIMITATIONS
-- ============================================================

-- CHECK 1 verifies:
-- * Expected row counts for all 12 staging views
-- * Raw-to-staging row count parity
-- * Uniqueness of each staging view's natural key
--
-- CHECK 2 verifies:
-- * One key business-rule metric per staging view
--
-- This script does NOT prove every transformed value
-- is correct. More detailed checks are documented
-- in the individual staging and validation scripts.
--
-- IMPORTANT MODELLING RULES:
--
-- 1. Raw data must remain unchanged.
-- 2. Retired hurt is not a team wicket.
-- 3. Retired out is not bowler credited.
-- 4. Super Over winners must be preserved.
-- 5. Adjusted chase targets require special handling.
-- 6. Powerplay positions are delivery-event references.
-- 7. Unattributed fielding events must not be guessed.
-- 8. Keep advanced metrics in the warehouse layer.
--
-- ============================================================
-- END: 10_validate_staging_views.sql
-- ============================================================
