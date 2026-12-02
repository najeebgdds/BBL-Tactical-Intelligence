
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 14A: BATTER INNINGS STATISTICS
-- ============================================================
-- File: 06_vw_batter_innings_stats.sql
-- Database: bbl_analytics_db
--
-- Grain: match_id + innings_number + batter_id
--
-- Supports:
-- - Highest individual innings
-- - Batting averages and strike rates
-- - Fours, sixes and ducks
-- - Fastest 30s, 50s and 100s
-- - Records by season, team and venue
--
-- Includes Super Overs with a flag so they can
-- be excluded from regular BBL career records.
-- ============================================================

CREATE OR REPLACE VIEW
warehouse.vw_batter_innings_stats AS

WITH batter_candidates AS (

    -- Include batters who faced deliveries.
    SELECT
        match_id,
        innings_number,
        batter_id AS player_id
    FROM staging.stg_deliveries
    WHERE batter_id IS NOT NULL

    UNION

    -- Include non-strikers who faced zero deliveries.
    SELECT
        match_id,
        innings_number,
        non_striker_id AS player_id
    FROM staging.stg_deliveries
    WHERE non_striker_id IS NOT NULL

    UNION

    -- Include players dismissed without facing.
    SELECT
        match_id,
        innings_number,
        player_out_id AS player_id
    FROM staging.stg_wickets
    WHERE player_out_id IS NOT NULL
),

running_batter_scores AS (

    SELECT
        d.match_id,
        d.innings_number,
        d.batter_id AS player_id,
        d.over_number,
        d.delivery_in_over,

        d.batter_runs,
        d.batter_ball_faced_flag,
        d.is_boundary_four,
        d.is_boundary_six,

        SUM(d.batter_runs) OVER (
            PARTITION BY
                d.match_id,
                d.innings_number,
                d.batter_id
            ORDER BY
                d.over_number,
                d.delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_batter_runs,

        SUM(d.batter_ball_faced_flag) OVER (
            PARTITION BY
                d.match_id,
                d.innings_number,
                d.batter_id
            ORDER BY
                d.over_number,
                d.delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_balls_faced

    FROM staging.stg_deliveries d
),

batting_aggregates AS (

    SELECT
        match_id,
        innings_number,
        player_id,

        SUM(batter_runs) AS runs_scored,

        SUM(batter_ball_faced_flag) AS balls_faced,

        COUNT(*) FILTER (
            WHERE is_boundary_four
        ) AS fours,

        COUNT(*) FILTER (
            WHERE is_boundary_six
        ) AS sixes,

        -- Balls faced when the milestone was first
        -- reached, NOT total balls in the innings.
        MIN(cumulative_balls_faced) FILTER (
            WHERE cumulative_batter_runs >= 30
        ) AS balls_to_30,

        MIN(cumulative_balls_faced) FILTER (
            WHERE cumulative_batter_runs >= 50
        ) AS balls_to_50,

        MIN(cumulative_balls_faced) FILTER (
            WHERE cumulative_batter_runs >= 100
        ) AS balls_to_100

    FROM running_batter_scores

    GROUP BY
        match_id,
        innings_number,
        player_id
),

dismissals AS (

    SELECT
        match_id,
        innings_number,
        player_out_id AS player_id,

        COUNT(*) FILTER (
            WHERE is_team_wicket
        ) AS dismissal_events

    FROM staging.stg_wickets

    WHERE player_out_id IS NOT NULL

    GROUP BY
        match_id,
        innings_number,
        player_out_id
)

SELECT

    -- Match dimensions
    c.match_id,
    m.season,
    m.match_date,
    m.venue,
    m.match_stage,

    -- Innings dimensions
    c.innings_number,
    i.is_super_over,
    i.batting_team,
    i.bowling_team AS opponent_team,

    -- Player
    c.player_id AS batter_id,
    p.player_name AS batter_name,

    -- Batting figures
    COALESCE(b.runs_scored, 0) AS runs_scored,
    COALESCE(b.balls_faced, 0) AS balls_faced,
    COALESCE(b.fours, 0) AS fours,
    COALESCE(b.sixes, 0) AS sixes,

    -- Dismissal status
    (
        COALESCE(x.dismissal_events, 0) > 0
    ) AS is_out,

    (
        COALESCE(x.dismissal_events, 0) = 0
    ) AS is_not_out,

    -- Individual innings strike rate
    ROUND(
        COALESCE(b.runs_scored, 0) * 100.0
        / NULLIF(b.balls_faced, 0),
        2
    ) AS strike_rate,

    -- Milestone indicators
    (COALESCE(b.runs_scored, 0) >= 30)
        AS reached_30,

    (COALESCE(b.runs_scored, 0) >= 50)
        AS reached_50,

    (COALESCE(b.runs_scored, 0) >= 100)
        AS reached_100,

    -- Fastest milestone calculations
    b.balls_to_30,
    b.balls_to_50,
    b.balls_to_100,

    -- Duck indicator
    (
        COALESCE(b.runs_scored, 0) = 0
        AND COALESCE(x.dismissal_events, 0) > 0
    ) AS is_duck

FROM batter_candidates c

JOIN staging.stg_innings i
    ON c.match_id = i.match_id
   AND c.innings_number = i.innings_number

JOIN staging.stg_matches m
    ON c.match_id = m.match_id

LEFT JOIN staging.stg_players p
    ON c.player_id = p.player_id

LEFT JOIN batting_aggregates b
    ON c.match_id = b.match_id
   AND c.innings_number = b.innings_number
   AND c.player_id = b.player_id

LEFT JOIN dismissals x
    ON c.match_id = x.match_id
   AND c.innings_number = x.innings_number
   AND c.player_id = x.player_id;


-- ============================================================
-- STEP 2: VALIDATION
-- ============================================================

WITH source_totals AS (

    SELECT
        SUM(batter_runs) AS batter_runs,
        SUM(batter_ball_faced_flag) AS balls_faced,

        COUNT(*) FILTER (
            WHERE is_boundary_four
        ) AS fours,

        COUNT(*) FILTER (
            WHERE is_boundary_six
        ) AS sixes

    FROM staging.stg_deliveries
),

view_totals AS (

    SELECT
        COUNT(*) AS player_innings,

        COUNT(*) FILTER (
            WHERE batter_name IS NULL
        ) AS missing_player_names,

        SUM(runs_scored) AS batter_runs,
        SUM(balls_faced) AS balls_faced,
        SUM(fours) AS fours,
        SUM(sixes) AS sixes,

        COUNT(*) FILTER (
            WHERE reached_30
        ) AS innings_30_plus,

        COUNT(*) FILTER (
            WHERE reached_50
        ) AS innings_50_plus,

        COUNT(*) FILTER (
            WHERE reached_100
        ) AS innings_100_plus

    FROM warehouse.vw_batter_innings_stats
)

SELECT
    v.player_innings,
    v.missing_player_names,

    v.batter_runs,
    v.balls_faced,
    v.fours,
    v.sixes,

    v.innings_30_plus,
    v.innings_50_plus,
    v.innings_100_plus,

    CASE
        WHEN v.batter_runs = s.batter_runs
         AND v.balls_faced = s.balls_faced
         AND v.fours = s.fours
         AND v.sixes = s.sixes
        THEN 'PASS'
        ELSE 'FAIL'
    END AS scoring_validation

FROM view_totals v
CROSS JOIN source_totals s;


-- ============================================================
-- END OF FILE
-- ============================================================
