
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 13C: MATCH MOMENTUM
-- ============================================================
-- File: 03_vw_match_momentum.sql
-- Database: bbl_analytics_db
-- Target: warehouse.vw_match_momentum
--
-- Grain: One row per recorded delivery event
-- Expected rows: 153250
--
-- Supports:
-- 1. Match scoring worm charts
-- 2. Cumulative runs and wickets
-- 3. Ball-by-ball match comparisons
-- 4. Scoring acceleration and turning-point analysis
--
-- Raw and staging data remain unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE MATCH MOMENTUM VIEW
-- ============================================================

CREATE OR REPLACE VIEW warehouse.vw_match_momentum AS

WITH wicket_by_ball AS (

    -- Aggregate wickets first to avoid duplicating runs

    SELECT
        match_id,
        innings_number,
        over_number,
        delivery_in_over,

        COUNT(*) FILTER (
            WHERE is_team_wicket
        ) AS team_wickets_on_ball,

        COUNT(*) FILTER (
            WHERE is_bowler_wicket
        ) AS bowler_wickets_on_ball

    FROM staging.stg_wickets

    GROUP BY
        match_id,
        innings_number,
        over_number,
        delivery_in_over
),

base AS (

    SELECT
        d.match_id,
        m.season,
        m.match_date,
        m.venue,

        d.innings_number,
        i.is_super_over,
        i.batting_team,
        i.bowling_team,
        i.target_runs,
        i.target_balls,
        i.penalty_runs_pre,
        i.penalty_runs_post,

        d.over_number,
        d.delivery_in_over,
        d.delivery_in_innings,
        d.actual_delivery,

        d.batter_id,
        d.batter,
        d.bowler_id,
        d.bowler,

        d.batter_runs,
        d.extras_runs,
        d.total_runs,
        d.bowler_runs_conceded,

        d.legal_ball_flag,
        d.is_wide,
        d.is_no_ball,
        d.is_boundary_four,
        d.is_boundary_six,

        COALESCE(w.team_wickets_on_ball, 0)
            AS team_wickets_on_ball,

        COALESCE(w.bowler_wickets_on_ball, 0)
            AS bowler_wickets_on_ball

    FROM staging.stg_deliveries d

    JOIN staging.stg_innings i
        ON d.match_id = i.match_id
       AND d.innings_number = i.innings_number

    JOIN staging.stg_matches m
        ON d.match_id = m.match_id

    LEFT JOIN wicket_by_ball w
        ON d.match_id = w.match_id
       AND d.innings_number = w.innings_number
       AND d.over_number = w.over_number
       AND d.delivery_in_over = w.delivery_in_over
),

running AS (

    SELECT
        b.*,

        ROW_NUMBER() OVER (
            PARTITION BY match_id, innings_number
            ORDER BY over_number, delivery_in_over
        ) AS event_number,

        COUNT(*) OVER (
            PARTITION BY match_id, innings_number
        ) AS events_in_innings,

        SUM(legal_ball_flag) OVER (
            PARTITION BY match_id, innings_number
            ORDER BY over_number, delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS legal_balls_bowled,

        SUM(total_runs) OVER (
            PARTITION BY match_id, innings_number
            ORDER BY over_number, delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_delivery_runs,

        SUM(team_wickets_on_ball) OVER (
            PARTITION BY match_id, innings_number
            ORDER BY over_number, delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_team_wickets,

        SUM(bowler_wickets_on_ball) OVER (
            PARTITION BY match_id, innings_number
            ORDER BY over_number, delivery_in_over
            ROWS BETWEEN UNBOUNDED PRECEDING
                     AND CURRENT ROW
        ) AS cumulative_bowler_wickets

    FROM base b
)

SELECT

    -- Match and innings information
    match_id,
    season,
    match_date,
    venue,
    innings_number,
    is_super_over,
    batting_team,
    bowling_team,
    target_runs,
    target_balls,

    -- Delivery position
    over_number,
    delivery_in_over,
    delivery_in_innings,
    actual_delivery,
    event_number,
    events_in_innings,

    -- Players
    batter_id,
    batter,
    bowler_id,
    bowler,

    -- Runs on this delivery
    batter_runs,
    extras_runs,
    total_runs,
    bowler_runs_conceded,

    -- Delivery classifications
    legal_ball_flag,
    is_wide,
    is_no_ball,
    is_boundary_four,
    is_boundary_six,

    -- Wickets on this delivery
    team_wickets_on_ball,
    bowler_wickets_on_ball,

    -- Running metrics
    legal_balls_bowled,
    cumulative_delivery_runs,
    cumulative_team_wickets,
    cumulative_bowler_wickets,

    -- Running score including pre-innings penalties.
    -- Post-innings penalties are included at the
    -- final recorded event of the innings.
    (
        cumulative_delivery_runs
        + COALESCE(penalty_runs_pre, 0)
        + CASE
            WHEN event_number = events_in_innings
            THEN COALESCE(penalty_runs_post, 0)
            ELSE 0
          END
    ) AS cumulative_innings_runs

FROM running;


-- ============================================================
-- STEP 2: VALIDATE MOMENTUM VIEW
-- ============================================================

WITH final_events AS (

    SELECT
        match_id,
        innings_number,
        cumulative_innings_runs,
        legal_balls_bowled,
        cumulative_team_wickets

    FROM warehouse.vw_match_momentum

    WHERE event_number = events_in_innings
)

SELECT

    (
        SELECT COUNT(*)
        FROM warehouse.vw_match_momentum
    ) AS total_delivery_events,

    (
        SELECT COUNT(DISTINCT (
            match_id,
            innings_number,
            over_number,
            delivery_in_over
        ))
        FROM warehouse.vw_match_momentum
    ) AS unique_delivery_events,

    COUNT(*) AS innings_final_points,

    SUM(f.cumulative_innings_runs)
        AS total_innings_runs,

    SUM(f.legal_balls_bowled)
        AS total_legal_balls,

    SUM(f.cumulative_team_wickets)
        AS total_team_wickets,

    COUNT(*) FILTER (
        WHERE f.cumulative_innings_runs
              IS DISTINCT FROM i.innings_runs
    ) AS innings_score_mismatches,

    COUNT(*) FILTER (
        WHERE f.legal_balls_bowled
              IS DISTINCT FROM i.legal_balls

           OR f.cumulative_team_wickets
              IS DISTINCT FROM i.team_wickets_lost
    ) AS ball_or_wicket_mismatches

FROM final_events f

JOIN warehouse.vw_innings_summary i
    ON f.match_id = i.match_id
   AND f.innings_number = i.innings_number;


-- ============================================================
-- MODELLING NOTES
-- ============================================================

-- 1. One row represents one delivery event,
--    including wides and no-balls.
--
-- 2. Delivery order uses the validated composite
--    delivery identifiers.
--
-- 3. Legal-ball counts may repeat on illegal deliveries.
--
-- 4. Pre-innings penalty runs are included from the
--    beginning of the innings sequence.
--
-- 5. Post-innings penalty runs are included only
--    in the final cumulative score.
--
-- 6. Regular innings and Super Overs remain identifiable.
--
-- 7. Powerplay phase classification will be handled
--    separately using source powerplay boundaries.
--
-- 8. No win probabilities are inferred here.
--
-- ============================================================
-- END OF FILE
-- ============================================================
