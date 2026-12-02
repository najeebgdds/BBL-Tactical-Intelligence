
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 13A: WAREHOUSE - INNINGS SUMMARY
-- ============================================================
-- File: 01_vw_innings_summary.sql
-- Database: bbl_analytics_db
--
-- Sources:
-- staging.stg_matches
-- staging.stg_innings
-- staging.stg_deliveries
-- staging.stg_wickets
--
-- Target: warehouse.vw_innings_summary
-- Grain: match_id + innings_number
-- Expected rows: 1326
--
-- Purpose:
-- 1. Calculate innings scores including penalties
-- 2. Count legal deliveries and calculate run rates
-- 3. Separate team wickets and bowler wickets
-- 4. Calculate boundaries and bowling runs conceded
-- 5. Preserve regular and Super Over innings
--
-- Raw and staging data remain unchanged.
-- ============================================================

CREATE OR REPLACE VIEW warehouse.vw_innings_summary AS

WITH delivery_summary AS (

    SELECT
        match_id,
        innings_number,

        COUNT(*) AS delivery_records,

        SUM(legal_ball_flag) AS legal_balls,

        SUM(batter_runs) AS batter_runs,

        SUM(extras_runs) AS extras_runs,

        SUM(total_runs) AS delivery_runs,

        SUM(bowler_runs_conceded)
            AS bowler_runs_conceded,

        COUNT(*) FILTER (
            WHERE is_boundary_four
        ) AS boundary_fours,

        COUNT(*) FILTER (
            WHERE is_boundary_six
        ) AS boundary_sixes

    FROM staging.stg_deliveries

    GROUP BY
        match_id,
        innings_number
),

wicket_summary AS (

    SELECT
        match_id,
        innings_number,

        COUNT(*) AS recorded_wicket_events,

        COUNT(*) FILTER (
            WHERE is_team_wicket
        ) AS team_wickets_lost,

        COUNT(*) FILTER (
            WHERE is_bowler_wicket
        ) AS bowler_wickets,

        COUNT(*) FILTER (
            WHERE is_retired_hurt
        ) AS retired_hurt_events

    FROM staging.stg_wickets

    GROUP BY
        match_id,
        innings_number
)

SELECT

    -- Match details
    i.match_id,
    m.season,
    m.match_date,
    m.venue,
    m.match_stage,

    -- Innings details
    i.innings_number,
    i.batting_team,
    i.bowling_team,
    i.is_super_over,
    i.innings_type,

    -- Target details
    i.target_runs,
    i.target_overs,
    i.target_balls,

    i.overs_recorded,

    -- Delivery counts
    COALESCE(d.delivery_records, 0)
        AS delivery_records,

    COALESCE(d.legal_balls, 0)
        AS legal_balls,

    -- Batting and extras
    COALESCE(d.batter_runs, 0)
        AS batter_runs,

    COALESCE(d.extras_runs, 0)
        AS extras_runs,

    COALESCE(d.delivery_runs, 0)
        AS delivery_runs,

    -- Penalties
    COALESCE(i.penalty_runs_total, 0)
        AS penalty_runs_total,

    -- Complete team innings score
    (
        COALESCE(d.delivery_runs, 0)
        + COALESCE(i.penalty_runs_total, 0)
    ) AS innings_runs,

    -- Bowler runs conceded
    COALESCE(d.bowler_runs_conceded, 0)
        AS bowler_runs_conceded,

    -- Boundaries
    COALESCE(d.boundary_fours, 0)
        AS boundary_fours,

    COALESCE(d.boundary_sixes, 0)
        AS boundary_sixes,

    -- Wicket classifications
    COALESCE(w.recorded_wicket_events, 0)
        AS recorded_wicket_events,

    COALESCE(w.team_wickets_lost, 0)
        AS team_wickets_lost,

    COALESCE(w.bowler_wickets, 0)
        AS bowler_wickets,

    COALESCE(w.retired_hurt_events, 0)
        AS retired_hurt_events,

    -- Run rate per six legal balls
    ROUND(
        (
            COALESCE(d.delivery_runs, 0)
            + COALESCE(i.penalty_runs_total, 0)
        ) * 6.0
        / NULLIF(d.legal_balls, 0),
        2
    ) AS innings_run_rate

FROM staging.stg_innings i

JOIN staging.stg_matches m
    ON i.match_id = m.match_id

LEFT JOIN delivery_summary d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number

LEFT JOIN wicket_summary w
    ON i.match_id = w.match_id
   AND i.innings_number = w.innings_number;


-- ============================================================
-- STEP 2: VALIDATE WAREHOUSE INNINGS SUMMARY
-- ============================================================

SELECT
    COUNT(*) AS total_innings,

    COUNT(DISTINCT (match_id, innings_number))
        AS unique_innings,

    COUNT(*) FILTER (
        WHERE is_super_over = TRUE
    ) AS super_over_innings,

    SUM(delivery_records)
        AS total_delivery_records,

    SUM(legal_balls)
        AS total_legal_balls,

    SUM(delivery_runs)
        AS total_delivery_runs,

    SUM(penalty_runs_total)
        AS total_penalty_runs,

    SUM(innings_runs)
        AS total_innings_runs,

    SUM(team_wickets_lost)
        AS total_team_wickets,

    SUM(bowler_wickets)
        AS total_bowler_wickets

FROM warehouse.vw_innings_summary;

-- ============================================================
-- END OF FILE: 01_vw_innings_summary.sql
-- ============================================================
