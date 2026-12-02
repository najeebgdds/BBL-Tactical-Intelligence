
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12A: MATCHES STAGING
-- File: 01_stg_matches.sql
-- Database: bbl_analytics_db
--
-- Purpose:
-- Standardise match data and derive reusable match fields.
--
-- Source: raw.matches
-- Target: staging.stg_matches
--
-- Grain: One row per match_id
-- Expected rows: 662
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_matches AS

SELECT
    -- Match identity
    m.match_id,
    m.source_file,
    NULLIF(BTRIM(m.season), '') AS season,
    m.match_date,
    m.match_dates_json,

    -- Location
    NULLIF(BTRIM(m.city), '') AS city,
    NULLIF(BTRIM(m.venue), '') AS venue,

    -- Match format
    NULLIF(BTRIM(m.match_type), '') AS match_type,
    NULLIF(BTRIM(m.gender), '') AS gender,
    NULLIF(BTRIM(m.team_type), '') AS team_type,
    m.scheduled_overs,
    m.balls_per_over,

    -- Tournament details
    NULLIF(BTRIM(m.event_name), '') AS event_name,
    m.match_number,
    NULLIF(BTRIM(m.match_stage), '') AS match_stage,

    -- Teams
    NULLIF(BTRIM(m.team_1), '') AS team_1,
    NULLIF(BTRIM(m.team_2), '') AS team_2,

    -- Toss
    NULLIF(BTRIM(m.toss_winner), '') AS toss_winner,
    NULLIF(BTRIM(m.toss_decision), '') AS toss_decision,

    -- Original match outcome
    NULLIF(BTRIM(m.winner), '') AS winner,
    m.win_by_runs,
    m.win_by_wickets,
    NULLIF(BTRIM(m.outcome_result), '') AS outcome_result,
    NULLIF(BTRIM(m.outcome_method), '') AS outcome_method,
    NULLIF(BTRIM(m.eliminator_winner), '')
        AS eliminator_winner,

    -- Original player-of-match data
    m.player_of_match_json,

    -- Source metadata
    m.source_created,
    m.source_revision,
    m.source_data_version,

    -- ========================================================
    -- DERIVED MATCH FIELDS
    -- ========================================================

    -- Final winner includes Super Over winners
    COALESCE(
        NULLIF(BTRIM(m.winner), ''),
        NULLIF(BTRIM(m.eliminator_winner), '')
    ) AS final_winner,

    -- Preserve regulation-match outcome classification
    CASE
        WHEN LOWER(BTRIM(m.outcome_result)) = 'no result'
            THEN 'no_result'

        WHEN LOWER(BTRIM(m.outcome_result)) = 'tie'
            THEN 'tie'

        WHEN NULLIF(BTRIM(m.winner), '') IS NOT NULL
            THEN 'result'

        ELSE 'unknown'
    END AS result_category,

    -- Tied regulation matches
    (
        LOWER(BTRIM(m.outcome_result)) = 'tie'
    ) AS is_tie,

    -- No-result matches
    (
        LOWER(BTRIM(m.outcome_result)) = 'no result'
    ) AS is_no_result,

    -- Super Over participation
    EXISTS (
        SELECT 1
        FROM raw.innings i
        WHERE i.match_id = m.match_id
          AND i.is_super_over = TRUE
    ) AS has_super_over

FROM raw.matches m;


-- ============================================================
-- VALIDATION: MATCH STAGING
-- ============================================================

SELECT
    COUNT(*) AS total_matches,

    COUNT(DISTINCT match_id) AS unique_matches,

    COUNT(*) FILTER (
        WHERE result_category = 'no_result'
    ) AS no_result_matches,

    COUNT(*) FILTER (
        WHERE result_category = 'tie'
    ) AS tied_matches,

    COUNT(*) FILTER (
        WHERE has_super_over = TRUE
    ) AS super_over_matches,

    COUNT(*) FILTER (
        WHERE final_winner IS NOT NULL
    ) AS matches_with_final_winner

FROM staging.stg_matches;

-- ============================================================
-- END OF FILE
-- ============================================================
