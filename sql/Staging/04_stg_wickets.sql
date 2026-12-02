
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12D: WICKETS STAGING
-- ============================================================
-- File: 04_stg_wickets.sql
-- Database: bbl_analytics_db
-- Source: raw.wickets
-- Target: staging.stg_wickets
--
-- Grain: One row per wicket_id
-- Expected rows: 8203
--
-- Purpose:
-- 1. Standardise wicket information
-- 2. Identify actual team wickets lost
-- 3. Identify bowler-credited wickets
-- 4. Classify retirement events
-- 5. Preserve fielding information
--
-- Raw data remains unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE STAGING VIEW
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_wickets AS

SELECT

    -- Wicket identifiers
    w.wicket_id,
    w.match_id,
    w.innings_number,
    w.over_number,
    w.delivery_in_over,
    w.wicket_number,

    -- Dismissal information
    LOWER(NULLIF(BTRIM(w.dismissal_type), ''))
        AS dismissal_type,

    NULLIF(BTRIM(w.player_out), '')
        AS player_out,

    w.player_out_id,

    NULLIF(BTRIM(w.bowler), '')
        AS bowler,

    w.bowler_id,

    -- Original fielder count
    w.fielder_count,


    -- ========================================================
    -- DERIVED FIELDS
    -- ========================================================

    -- Actual team wicket:
    -- Retired hurt does not count as a wicket lost.

    CASE
        WHEN LOWER(BTRIM(w.dismissal_type)) = 'retired hurt'
            THEN FALSE
        ELSE TRUE
    END AS is_team_wicket,


    -- Bowler-credited wicket:
    -- Excludes run outs, retirements and
    -- obstructing the field.

    CASE
        WHEN LOWER(BTRIM(w.dismissal_type)) IN (
            'bowled',
            'caught',
            'caught and bowled',
            'lbw',
            'stumped',
            'hit wicket'
        )
            THEN TRUE
        ELSE FALSE
    END AS is_bowler_wicket,


    -- Retired hurt
    (
        LOWER(BTRIM(w.dismissal_type)) = 'retired hurt'
    ) AS is_retired_hurt,


    -- Retired out
    (
        LOWER(BTRIM(w.dismissal_type)) = 'retired out'
    ) AS is_retired_out,


    -- Caught and bowled
    (
        LOWER(BTRIM(w.dismissal_type)) = 'caught and bowled'
    ) AS is_caught_and_bowled,


    -- Run out
    (
        LOWER(BTRIM(w.dismissal_type)) = 'run out'
    ) AS is_run_out,


    -- Number of recorded fielders
    COALESCE(w.fielder_count, 0)
        AS recorded_fielder_count

FROM raw.wickets w;


-- ============================================================
-- STEP 2: VALIDATE WICKET CLASSIFICATIONS
-- ============================================================

SELECT
    COUNT(*) AS total_wicket_events,

    COUNT(DISTINCT wicket_id)
        AS unique_wicket_events,

    COUNT(*) FILTER (
        WHERE is_team_wicket
    ) AS team_wickets,

    COUNT(*) FILTER (
        WHERE is_bowler_wicket
    ) AS bowler_wickets,

    COUNT(*) FILTER (
        WHERE is_retired_hurt
    ) AS retired_hurt_events,

    COUNT(*) FILTER (
        WHERE is_retired_out
    ) AS retired_out_events,

    COUNT(*) FILTER (
        WHERE is_caught_and_bowled
    ) AS caught_and_bowled_events,

    COUNT(*) FILTER (
        WHERE is_run_out
    ) AS run_out_events

FROM staging.stg_wickets;


-- ============================================================
-- STEP 3: VALIDATE FIELDER COUNTS
-- ============================================================

SELECT
    SUM(recorded_fielder_count)
        AS recorded_fielder_involvements,

    COUNT(*) FILTER (
        WHERE recorded_fielder_count > 1
    ) AS multiple_fielder_events,

    COUNT(*) FILTER (
        WHERE recorded_fielder_count = 0
    ) AS events_without_recorded_fielders

FROM staging.stg_wickets;


-- ============================================================
-- END OF FILE: 04_stg_wickets.sql
-- ============================================================
