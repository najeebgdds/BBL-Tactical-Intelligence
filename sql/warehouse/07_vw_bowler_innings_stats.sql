
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 14B: BOWLER INNINGS STATISTICS
-- ============================================================
-- File: 07_vw_bowler_innings_stats.sql
-- Database: bbl_analytics_db
--
-- Grain: match_id + innings_number + bowler_id
--
-- Supports:
-- 1. Best bowling figures
-- 2. Most wickets
-- 3. Bowling average, economy and strike rate
-- 4. Dot balls and boundaries conceded
-- 5. Four- and five-wicket hauls
-- 6. Season, venue and opponent analysis
--
-- Hat-tricks will be validated separately using
-- delivery sequence and wicket-event data.
--
-- Raw and staging data remain unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE BOWLING STATISTICS VIEW
-- ============================================================

CREATE OR REPLACE VIEW
warehouse.vw_bowler_innings_stats AS

WITH delivery_summary AS (

    SELECT
        d.match_id,
        d.innings_number,
        d.bowler_id,

        MAX(d.bowler) AS recorded_bowler_name,

        COUNT(*) AS delivery_events,

        SUM(d.legal_ball_flag) AS legal_balls,

        SUM(d.bowler_runs_conceded)
            AS runs_conceded,

        COUNT(*) FILTER (
            WHERE d.legal_ball_flag = 1
              AND d.total_runs = 0
        ) AS dot_balls,

        COUNT(*) FILTER (
            WHERE d.is_wide
        ) AS wide_deliveries,

        COUNT(*) FILTER (
            WHERE d.is_no_ball
        ) AS no_ball_deliveries,

        COUNT(*) FILTER (
            WHERE d.is_boundary_four
        ) AS fours_conceded,

        COUNT(*) FILTER (
            WHERE d.is_boundary_six
        ) AS sixes_conceded

    FROM staging.stg_deliveries d

    GROUP BY
        d.match_id,
        d.innings_number,
        d.bowler_id
),

wicket_summary AS (

    -- Aggregate wickets separately to prevent
    -- duplication of delivery statistics.

    SELECT
        w.match_id,
        w.innings_number,
        w.bowler_id,

        COUNT(*) FILTER (
            WHERE w.is_bowler_wicket
        ) AS wickets

    FROM staging.stg_wickets w

    GROUP BY
        w.match_id,
        w.innings_number,
        w.bowler_id
)

SELECT

    -- MATCH DIMENSIONS
    d.match_id,
    m.season,
    m.match_date,
    m.venue,
    m.match_stage,

    -- INNINGS AND TEAMS
    d.innings_number,
    i.is_super_over,
    i.bowling_team AS bowling_team,
    i.batting_team AS opponent_team,

    -- BOWLER
    d.bowler_id,

    COALESCE(
        p.player_name,
        d.recorded_bowler_name
    ) AS bowler_name,

    -- BOWLING FIGURES
    d.delivery_events,
    d.legal_balls,

    -- Cricket overs notation:
    -- e.g. 22 legal balls = 3.4 overs
    (
        (d.legal_balls / 6)::TEXT
        || '.'
        || (d.legal_balls % 6)::TEXT
    ) AS overs_bowled,

    d.runs_conceded,

    COALESCE(w.wickets, 0) AS wickets,

    -- ECONOMY: RUNS PER SIX LEGAL BALLS
    ROUND(
        d.runs_conceded * 6.0
        / NULLIF(d.legal_balls, 0),
        2
    ) AS economy_rate,

    -- BOWLING AVERAGE: RUNS PER WICKET
    ROUND(
        d.runs_conceded * 1.0
        / NULLIF(w.wickets, 0),
        2
    ) AS bowling_average,

    -- BOWLING STRIKE RATE: BALLS PER WICKET
    ROUND(
        d.legal_balls * 1.0
        / NULLIF(w.wickets, 0),
        2
    ) AS bowling_strike_rate,

    -- DOT BALLS
    d.dot_balls,

    ROUND(
        d.dot_balls * 100.0
        / NULLIF(d.legal_balls, 0),
        2
    ) AS dot_ball_percentage,

    -- EXTRAS BY TYPE
    d.wide_deliveries,
    d.no_ball_deliveries,

    -- BOUNDARIES CONCEDED
    d.fours_conceded,
    d.sixes_conceded,

    -- BOWLING MILESTONES
    (
        COALESCE(w.wickets, 0) >= 3
    ) AS three_plus_wickets,

    (
        COALESCE(w.wickets, 0) >= 4
    ) AS four_plus_wickets,

    (
        COALESCE(w.wickets, 0) >= 5
    ) AS five_plus_wickets

FROM delivery_summary d

JOIN staging.stg_innings i
    ON d.match_id = i.match_id
   AND d.innings_number = i.innings_number

JOIN staging.stg_matches m
    ON d.match_id = m.match_id

LEFT JOIN staging.stg_players p
    ON d.bowler_id = p.player_id

LEFT JOIN wicket_summary w
    ON d.match_id = w.match_id
   AND d.innings_number = w.innings_number
   AND d.bowler_id = w.bowler_id;


-- ============================================================
-- STEP 2: VALIDATE AGAINST STAGING
-- ============================================================

WITH source_deliveries AS (

    SELECT
        COUNT(*) AS delivery_events,
        SUM(legal_ball_flag) AS legal_balls,
        SUM(bowler_runs_conceded) AS runs_conceded

    FROM staging.stg_deliveries
),

source_wickets AS (

    SELECT
        COUNT(*) FILTER (
            WHERE is_bowler_wicket
        ) AS bowler_wickets

    FROM staging.stg_wickets
),

view_totals AS (

    SELECT
        COUNT(*) AS bowler_innings,

        COUNT(DISTINCT (
            match_id,
            innings_number,
            bowler_id
        )) AS unique_bowler_innings,

        COUNT(*) FILTER (
            WHERE bowler_name IS NULL
        ) AS missing_bowler_names,

        COUNT(*) FILTER (
            WHERE bowler_id IS NULL
        ) AS missing_bowler_ids,

        SUM(delivery_events) AS delivery_events,
        SUM(legal_balls) AS legal_balls,
        SUM(runs_conceded) AS runs_conceded,
        SUM(wickets) AS bowler_wickets,

        SUM(dot_balls) AS dot_balls,

        COUNT(*) FILTER (
            WHERE four_plus_wickets
        ) AS four_plus_wicket_hauls,

        COUNT(*) FILTER (
            WHERE five_plus_wickets
        ) AS five_plus_wicket_hauls

    FROM warehouse.vw_bowler_innings_stats
)

SELECT

    v.bowler_innings,
    v.unique_bowler_innings,
    v.missing_bowler_names,
    v.missing_bowler_ids,

    v.delivery_events,
    v.legal_balls,
    v.runs_conceded,
    v.bowler_wickets,

    v.dot_balls,
    v.four_plus_wicket_hauls,
    v.five_plus_wicket_hauls,

    CASE
        WHEN v.bowler_innings =
             v.unique_bowler_innings

         AND v.delivery_events =
             d.delivery_events

         AND v.legal_balls =
             d.legal_balls

         AND v.runs_conceded =
             d.runs_conceded

         AND v.bowler_wickets =
             w.bowler_wickets

        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM view_totals v
CROSS JOIN source_deliveries d
CROSS JOIN source_wickets w;


-- ============================================================
-- END OF FILE
-- ============================================================
