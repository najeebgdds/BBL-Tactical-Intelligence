
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12C: DELIVERY STAGING
-- ============================================================
-- File: 03_stg_deliveries.sql
-- Database: bbl_analytics_db
-- Source: raw.deliveries
-- Target: staging.stg_deliveries
--
-- Grain:
-- match_id + innings_number + over_number
--          + delivery_in_over
--
-- Expected rows: 153250
--
-- Purpose:
-- 1. Preserve ball-by-ball information
-- 2. Standardise player names
-- 3. Derive legal-ball and batter-ball indicators
-- 4. Identify extras and boundaries
-- 5. Derive bowler-conceded runs
-- 6. Flag wicket events and reviews
--
-- RAW DATA REMAINS UNCHANGED
-- ============================================================


-- ============================================================
-- STEP 1: CREATE STAGING VIEW
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_deliveries AS

SELECT

    -- --------------------------------------------------------
    -- DELIVERY IDENTIFIERS
    -- --------------------------------------------------------

    d.match_id,
    d.innings_number,
    d.over_number,
    d.delivery_in_over,
    d.delivery_in_innings,
    d.actual_delivery,


    -- --------------------------------------------------------
    -- PLAYERS
    -- --------------------------------------------------------

    NULLIF(BTRIM(d.batter), '') AS batter,
    d.batter_id,

    NULLIF(BTRIM(d.bowler), '') AS bowler,
    d.bowler_id,

    NULLIF(BTRIM(d.non_striker), '') AS non_striker,
    d.non_striker_id,


    -- --------------------------------------------------------
    -- ORIGINAL SCORING
    -- --------------------------------------------------------

    d.batter_runs,
    d.extras_runs,
    d.total_runs,

    d.wides,
    d.noballs,
    d.byes,
    d.legbyes,

    d.non_boundary,
    d.is_legal_delivery,
    d.wicket_count,
    d.has_review,
    d.has_replacement,

    -- Preserve source JSON
    d.raw_delivery_json,


    -- ========================================================
    -- DERIVED DELIVERY FIELDS
    -- ========================================================

    -- Legal deliveries:
    -- Wides and no-balls do not count as legal balls.

    CASE
        WHEN d.is_legal_delivery = TRUE THEN 1
        ELSE 0
    END AS legal_ball_flag,


    -- Batter balls faced:
    -- Wides are excluded.
    -- No-balls count towards batter balls faced.

    CASE
        WHEN COALESCE(d.wides, 0) > 0 THEN 0
        ELSE 1
    END AS batter_ball_faced_flag,


    -- --------------------------------------------------------
    -- EXTRAS FLAGS
    -- --------------------------------------------------------

    (COALESCE(d.wides, 0) > 0)
        AS is_wide,

    (COALESCE(d.noballs, 0) > 0)
        AS is_no_ball,

    (COALESCE(d.byes, 0) > 0)
        AS is_bye,

    (COALESCE(d.legbyes, 0) > 0)
        AS is_legbye,


    -- --------------------------------------------------------
    -- BOUNDARY FLAGS
    -- --------------------------------------------------------
    -- Respect the source non_boundary indicator.
    -- Not every four/six scored is necessarily a
    -- boundary (e.g., runs completed or overthrows).

    (
        d.batter_runs = 4
        AND d.non_boundary IS NOT TRUE
    ) AS is_boundary_four,

    (
        d.batter_runs = 6
        AND d.non_boundary IS NOT TRUE
    ) AS is_boundary_six,


    -- --------------------------------------------------------
    -- BOWLER RUNS CONCEDED
    -- --------------------------------------------------------
    -- Bowler is charged with:
    -- batter runs + wides + no-balls
    --
    -- Byes and leg-byes are not charged to bowler.

    (
        COALESCE(d.batter_runs, 0)
        + COALESCE(d.wides, 0)
        + COALESCE(d.noballs, 0)
    ) AS bowler_runs_conceded,


    -- --------------------------------------------------------
    -- WICKET EVENT FLAG
    -- --------------------------------------------------------
    -- Includes retired-hurt events.
    -- Actual wickets lost will be calculated
    -- from dismissal types in the wicket model.

    (
        COALESCE(d.wicket_count, 0) > 0
    ) AS has_wicket_event,


    -- --------------------------------------------------------
    -- REVIEW AND REPLACEMENT FLAGS
    -- --------------------------------------------------------

    COALESCE(d.has_review, FALSE)
        AS has_review_flag,

    COALESCE(d.has_replacement, FALSE)
        AS has_replacement_flag


FROM raw.deliveries d;


-- ============================================================
-- STEP 2: VERIFY STAGING RECORDS
-- ============================================================

SELECT
    COUNT(*) AS total_deliveries,

    COUNT(DISTINCT (
        match_id,
        innings_number,
        over_number,
        delivery_in_over
    )) AS unique_deliveries,

    SUM(legal_ball_flag)
        AS legal_deliveries,

    COUNT(*) FILTER (
        WHERE legal_ball_flag = 0
    ) AS illegal_deliveries,

    SUM(wicket_count)
        AS recorded_wicket_events,

    SUM(total_runs)
        AS total_delivery_runs

FROM staging.stg_deliveries;


-- ============================================================
-- STEP 3: VERIFY DERIVED CRICKET FIELDS
-- ============================================================

SELECT
    COUNT(*) FILTER (
        WHERE is_wide
    ) AS wide_deliveries,

    COUNT(*) FILTER (
        WHERE is_no_ball
    ) AS no_ball_deliveries,

    COUNT(*) FILTER (
        WHERE is_boundary_four
    ) AS boundary_fours,

    COUNT(*) FILTER (
        WHERE is_boundary_six
    ) AS boundary_sixes,

    SUM(batter_ball_faced_flag)
        AS batter_balls_faced,

    SUM(bowler_runs_conceded)
        AS total_bowler_runs_conceded,

    COUNT(*) FILTER (
        WHERE has_wicket_event
    ) AS wicket_event_deliveries

FROM staging.stg_deliveries;


-- ============================================================
-- END OF FILE: 03_stg_deliveries.sql
-- ============================================================
