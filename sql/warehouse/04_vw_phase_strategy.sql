
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 13D: POWERPLAY & PHASE STRATEGY
-- ============================================================
-- File: 04_vw_phase_strategy.sql
-- Database: bbl_analytics_db
--
-- Grain:
-- One row per match, innings, analytical family and phase.
--
-- Sources:
-- warehouse.vw_match_momentum
-- staging.stg_powerplays
--
-- Super Overs excluded from phase comparisons.
-- No changes to raw or staging data.
-- ============================================================

CREATE OR REPLACE VIEW warehouse.vw_phase_strategy AS

WITH powerplay_ranges AS (

    SELECT
        match_id,
        innings_number,
        powerplay_number,
        powerplay_type,
        start_position,
        end_position AS original_end_position,

        -- One documented, provisional correction.
        -- Original JSON verification remains outstanding.
        CASE
            WHEN match_id = '1386099'
             AND innings_number = 2
             AND start_position = '15.1'
             AND end_position = '165.6'
            THEN '16.6'
            ELSE end_position
        END AS effective_end_position,

        (
            match_id = '1386099'
            AND innings_number = 2
            AND start_position = '15.1'
            AND end_position = '165.6'
        ) AS has_inferred_boundary_correction

    FROM staging.stg_powerplays
),

parsed_ranges AS (

    SELECT
        p.*,

        SPLIT_PART(start_position, '.', 1)::INTEGER
            AS start_over,

        SPLIT_PART(start_position, '.', 2)::INTEGER
            AS start_ball,

        SPLIT_PART(effective_end_position, '.', 1)::INTEGER
            AS end_over,

        SPLIT_PART(effective_end_position, '.', 2)::INTEGER
            AS end_ball

    FROM powerplay_ranges p
),

classified_deliveries AS (

    SELECT
        d.match_id,
        d.season,
        d.match_date,
        d.venue,
        d.innings_number,
        d.batting_team,
        d.bowling_team,

        d.over_number,
        d.delivery_in_over,

        d.total_runs,
        d.batter_runs,
        d.extras_runs,
        d.legal_ball_flag,

        d.team_wickets_on_ball,
        d.bowler_wickets_on_ball,

        d.is_boundary_four,
        d.is_boundary_six,
        d.is_wide,
        d.is_no_ball,

        COALESCE(
            p.has_inferred_boundary_correction,
            FALSE
        ) AS has_inferred_boundary_correction,

        -- Phase based on recorded Powerplay boundaries.
        CASE
            WHEN p.powerplay_type = 'mandatory'
                THEN 'mandatory_powerplay'

            WHEN p.powerplay_type = 'batting'
                THEN 'power_surge'

            WHEN p.powerplay_type IS NULL
                THEN 'outside_powerplay'

            ELSE 'other_powerplay'
        END AS powerplay_role,

        -- Conventional full-length T20 over bands.
        -- Reduced-over match handling will be reviewed
        -- before comparisons across match lengths.
        CASE
            WHEN d.over_number BETWEEN 0 AND 5
                THEN 'opening_overs_1_6'

            WHEN d.over_number BETWEEN 6 AND 15
                THEN 'middle_overs_7_16'

            ELSE 'death_overs_17_plus'
        END AS over_period

    FROM warehouse.vw_match_momentum d

    LEFT JOIN parsed_ranges p
        ON d.match_id = p.match_id
       AND d.innings_number = p.innings_number

       AND (
           d.over_number,
           d.delivery_in_over
       ) >= (
           p.start_over,
           p.start_ball
       )

       AND (
           d.over_number,
           d.delivery_in_over
       ) <= (
           p.end_over,
           p.end_ball
       )

    WHERE d.is_super_over = FALSE
),

phase_rows AS (

    SELECT
        d.*,
        x.analysis_family,
        x.phase_name

    FROM classified_deliveries d

    CROSS JOIN LATERAL (

        VALUES

        (
            'powerplay_role'::TEXT,
            d.powerplay_role
        ),

        (
            'over_period'::TEXT,
            d.over_period
        )

    ) AS x(analysis_family, phase_name)
)

SELECT

    -- Dimensions for Tableau
    match_id,
    season,
    match_date,
    venue,
    innings_number,
    batting_team,
    bowling_team,

    analysis_family,
    phase_name,

    -- Deliveries and scoring
    COUNT(*) AS delivery_events,

    SUM(legal_ball_flag) AS legal_balls,

    SUM(total_runs) AS runs_scored,

    SUM(batter_runs) AS batter_runs,

    SUM(extras_runs) AS extras_runs,

    -- Wickets
    SUM(team_wickets_on_ball)
        AS team_wickets_lost,

    SUM(bowler_wickets_on_ball)
        AS bowler_wickets,

    -- Boundary events
    COUNT(*) FILTER (
        WHERE is_boundary_four
    ) AS fours,

    COUNT(*) FILTER (
        WHERE is_boundary_six
    ) AS sixes,

    -- Extras and dot balls
    COUNT(*) FILTER (
        WHERE is_wide
    ) AS wide_deliveries,

    COUNT(*) FILTER (
        WHERE is_no_ball
    ) AS no_ball_deliveries,

    COUNT(*) FILTER (
        WHERE legal_ball_flag = 1
          AND total_runs = 0
    ) AS scoreless_legal_balls,

    -- Scoring rate per six legal balls
    ROUND(
        SUM(total_runs) * 6.0
        / NULLIF(SUM(legal_ball_flag), 0),
        2
    ) AS phase_run_rate,

    -- Team wickets per six legal balls
    ROUND(
        SUM(team_wickets_on_ball) * 6.0
        / NULLIF(SUM(legal_ball_flag), 0),
        3
    ) AS wickets_per_six_balls,

    -- Audit our provisional correction
    COUNT(*) FILTER (
        WHERE has_inferred_boundary_correction
    ) AS inferred_correction_events

FROM phase_rows

GROUP BY
    match_id,
    season,
    match_date,
    venue,
    innings_number,
    batting_team,
    bowling_team,
    analysis_family,
    phase_name;


-- ============================================================
-- VALIDATION 1:
-- EACH ANALYTICAL FAMILY MUST RECONCILE
-- TO THE ORIGINAL REGULAR-INNINGS DELIVERIES
-- ============================================================

WITH expected AS (

    SELECT
        COUNT(*) AS delivery_events,
        SUM(legal_ball_flag) AS legal_balls,
        SUM(total_runs) AS runs_scored,
        SUM(team_wickets_on_ball) AS team_wickets_lost

    FROM warehouse.vw_match_momentum
    WHERE is_super_over = FALSE
),

actual AS (

    SELECT
        analysis_family,
        SUM(delivery_events) AS delivery_events,
        SUM(legal_balls) AS legal_balls,
        SUM(runs_scored) AS runs_scored,
        SUM(team_wickets_lost) AS team_wickets_lost

    FROM warehouse.vw_phase_strategy
    GROUP BY analysis_family
)

SELECT
    a.analysis_family,

    a.delivery_events,
    a.legal_balls,
    a.runs_scored,
    a.team_wickets_lost,

    CASE
        WHEN a.delivery_events = e.delivery_events
         AND a.legal_balls = e.legal_balls
         AND a.runs_scored = e.runs_scored
         AND a.team_wickets_lost = e.team_wickets_lost
        THEN 'PASS'
        ELSE 'FAIL'
    END AS validation_status

FROM actual a
CROSS JOIN expected e
ORDER BY a.analysis_family;


-- ============================================================
-- VALIDATION 2:
-- CHECK THE CORRECTED MATCH'S POWER SURGE
-- ============================================================

SELECT
    match_id,
    innings_number,
    phase_name,
    delivery_events,
    legal_balls,
    runs_scored,
    team_wickets_lost,
    inferred_correction_events

FROM warehouse.vw_phase_strategy

WHERE match_id = '1386099'
  AND innings_number = 2
  AND analysis_family = 'powerplay_role'
  AND phase_name = 'power_surge';


-- ============================================================
-- END OF FILE
-- ============================================================
