
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 13B: MATCH SUMMARY
-- ============================================================
-- File: 02_vw_match_summary.sql
-- Database: bbl_analytics_db
--
-- Sources:
-- staging.stg_matches
-- warehouse.vw_innings_summary
--
-- Target: warehouse.vw_match_summary
-- Grain: One row per match_id
-- Expected rows: 662
--
-- Purpose:
-- 1. Preserve match results and tournament information
-- 2. Combine first and second innings scorecards
-- 3. Identify batting-first and chasing victories
-- 4. Handle tied matches and Super Over winners
-- 5. Flag potentially adjusted chase targets
--
-- Raw and staging tables remain unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE MATCH SUMMARY VIEW
-- ============================================================

CREATE OR REPLACE VIEW warehouse.vw_match_summary AS

SELECT

    -- MATCH DETAILS
    m.match_id,
    m.season,
    m.match_date,
    m.city,
    m.venue,
    m.event_name,
    m.match_number,
    m.match_stage,
    m.scheduled_overs,

    -- TEAMS
    m.team_1,
    m.team_2,

    -- TOSS
    m.toss_winner,
    m.toss_decision,

    -- ORIGINAL RESULT
    m.winner,
    m.eliminator_winner,
    m.final_winner,
    m.result_category,
    m.outcome_method,
    m.win_by_runs,
    m.win_by_wickets,
    m.is_tie,
    m.is_no_result,
    m.has_super_over,

    -- FIRST INNINGS
    i1.batting_team AS batting_first_team,
    i1.bowling_team AS bowling_first_team,
    i1.innings_runs AS first_innings_runs,
    i1.team_wickets_lost AS first_innings_wickets,
    i1.legal_balls AS first_innings_legal_balls,
    i1.innings_run_rate AS first_innings_run_rate,

    -- SECOND INNINGS
    i2.batting_team AS chasing_team,
    i2.bowling_team AS defending_team,
    i2.innings_runs AS second_innings_runs,
    i2.team_wickets_lost AS second_innings_wickets,
    i2.legal_balls AS second_innings_legal_balls,
    i2.innings_run_rate AS second_innings_run_rate,

    -- CHASE TARGET
    i2.target_runs AS chase_target,
    i2.target_balls AS chase_target_balls,

    -- RESULT CLASSIFICATION
    CASE
        WHEN m.is_no_result
            THEN 'no_result'

        WHEN m.is_tie AND m.has_super_over
            THEN 'super_over'

        WHEN m.is_tie
            THEN 'unresolved_tie'

        WHEN m.winner IS NOT NULL
            THEN 'regulation_result'

        ELSE 'unknown'
    END AS match_decision_type,

    -- WON BY BATTING FIRST?
    -- NULL means a regulation victory cannot be
    -- determined from the available match data.
    CASE
        WHEN m.winner IS NULL
          OR i1.match_id IS NULL
          OR i2.match_id IS NULL
            THEN NULL
        ELSE m.winner = i1.batting_team
    END AS batting_first_won_regulation,

    -- WON BY CHASING?
    CASE
        WHEN m.winner IS NULL
          OR i1.match_id IS NULL
          OR i2.match_id IS NULL
            THEN NULL
        ELSE m.winner = i2.batting_team
    END AS chasing_won_regulation,

    -- TARGET DIFFERENCE
    -- A nonzero difference may indicate a revised
    -- target. It is not automatically a data error.
    CASE
        WHEN i1.innings_runs IS NOT NULL
         AND i2.target_runs IS NOT NULL
        THEN i2.target_runs - (i1.innings_runs + 1)
        ELSE NULL
    END AS target_adjustment_runs,

    -- FLAG POTENTIALLY ADJUSTED TARGETS
    CASE
        WHEN i1.innings_runs IS NOT NULL
         AND i2.target_runs IS NOT NULL
        THEN i2.target_runs <> (i1.innings_runs + 1)
        ELSE NULL
    END AS has_adjusted_target

FROM staging.stg_matches m

LEFT JOIN warehouse.vw_innings_summary i1
    ON m.match_id = i1.match_id
   AND i1.innings_number = 1
   AND i1.is_super_over = FALSE

LEFT JOIN warehouse.vw_innings_summary i2
    ON m.match_id = i2.match_id
   AND i2.innings_number = 2
   AND i2.is_super_over = FALSE;


-- ============================================================
-- STEP 2: VALIDATE MATCH SUMMARY
-- ============================================================

SELECT

    COUNT(*) AS total_matches,

    COUNT(DISTINCT match_id) AS unique_matches,

    COUNT(*) FILTER (
        WHERE is_no_result
    ) AS no_result_matches,

    COUNT(*) FILTER (
        WHERE is_tie
    ) AS tied_matches,

    COUNT(*) FILTER (
        WHERE has_super_over
    ) AS super_over_matches,

    COUNT(*) FILTER (
        WHERE final_winner IS NOT NULL
    ) AS matches_with_final_winner,

    COUNT(*) FILTER (
        WHERE batting_first_team IS NOT NULL
    ) AS matches_with_first_innings,

    COUNT(*) FILTER (
        WHERE chasing_team IS NOT NULL
    ) AS matches_with_second_innings,

    COUNT(*) FILTER (
        WHERE has_adjusted_target IS TRUE
    ) AS potentially_adjusted_targets,

    COUNT(*) FILTER (
        WHERE batting_first_won_regulation
    ) AS batting_first_wins,

    COUNT(*) FILTER (
        WHERE chasing_won_regulation
    ) AS chasing_wins

FROM warehouse.vw_match_summary;


-- ============================================================
-- END OF FILE: 02_vw_match_summary.sql
-- ============================================================
