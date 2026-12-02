
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12B: INNINGS STAGING
-- ============================================================
-- File: 02_stg_innings.sql
-- Database: bbl_analytics_db
-- Source: raw.innings
-- Target: staging.stg_innings
--
-- Grain: One row per match_id + innings_number
-- Expected rows: 1326
--
-- Purpose:
-- 1. Standardise innings team names
-- 2. Preserve original innings information
-- 3. Handle penalty runs
-- 4. Classify regular and Super Over innings
-- 5. Identify innings with targets
-- 6. Identify miscounted-over metadata
-- 7. Convert cricket over notation into legal balls
--
-- Raw data remains unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE STAGING VIEW
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_innings AS

SELECT

    -- --------------------------------------------------------
    -- ORIGINAL INNINGS IDENTIFIERS
    -- --------------------------------------------------------

    i.match_id,
    i.innings_number,


    -- --------------------------------------------------------
    -- STANDARDISED TEAM NAMES
    -- --------------------------------------------------------

    NULLIF(BTRIM(i.batting_team), '')
        AS batting_team,

    NULLIF(BTRIM(i.bowling_team), '')
        AS bowling_team,


    -- --------------------------------------------------------
    -- ORIGINAL INNINGS INFORMATION
    -- --------------------------------------------------------

    i.is_super_over,
    i.target_runs,

    NULLIF(BTRIM(i.target_overs), '')
        AS target_overs,

    i.overs_recorded,
    i.powerplay_periods,

    i.penalty_runs_pre,
    i.penalty_runs_post,

    i.miscounted_overs_json,


    -- ========================================================
    -- DERIVED STAGING FIELDS
    -- ========================================================

    -- Total penalty runs
    COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
        AS penalty_runs_total,


    -- Identify innings with penalties
    (
        COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
    ) <> 0 AS has_penalty_runs,


    -- Regular innings versus Super Overs
    CASE
        WHEN i.is_super_over = TRUE
            THEN 'super_over'
        ELSE 'regular'
    END AS innings_type,


    -- Identify innings with a chase target
    (
        i.target_runs IS NOT NULL
    ) AS has_target,


    -- Identify miscounted-over metadata
    (
        NULLIF(BTRIM(i.miscounted_overs_json), '')
        IS NOT NULL
    ) AS has_miscounted_over_notes,


    -- --------------------------------------------------------
    -- CONVERT CRICKET OVERS TO LEGAL BALLS
    -- --------------------------------------------------------
    -- Examples:
    -- 5.3  = (5 * 6) + 3 = 33 balls
    -- 12.0 = (12 * 6) + 0 = 72 balls
    -- 20.0 = (20 * 6) + 0 = 120 balls
    --
    -- Target overs notation was validated previously:
    -- 656 values, zero invalid formats.
    -- --------------------------------------------------------

    CASE
        WHEN NULLIF(BTRIM(i.target_overs), '') IS NULL
            THEN NULL

        ELSE
            SPLIT_PART(
                BTRIM(i.target_overs),
                '.',
                1
            )::INTEGER * 6

            +

            COALESCE(
                NULLIF(
                    SPLIT_PART(
                        BTRIM(i.target_overs),
                        '.',
                        2
                    ),
                    ''
                )::INTEGER,
                0
            )

    END AS target_balls

FROM raw.innings i;


-- ============================================================
-- STEP 2: VERIFY STAGING RECORD COUNTS
-- ============================================================

SELECT
    COUNT(*) AS total_innings,

    COUNT(DISTINCT (match_id, innings_number))
        AS unique_innings,

    COUNT(*) FILTER (
        WHERE innings_type = 'super_over'
    ) AS super_over_innings,

    COUNT(*) FILTER (
        WHERE has_target = TRUE
    ) AS innings_with_target,

    COUNT(*) FILTER (
        WHERE has_penalty_runs = TRUE
    ) AS innings_with_penalties,

    SUM(penalty_runs_total)
        AS total_penalty_runs

FROM staging.stg_innings;

-- EXPECTED:
-- total_innings:          1326
-- unique_innings:         1326
-- super_over_innings:        8
-- innings_with_target:    656
-- innings_with_penalties:   2
-- total_penalty_runs:      10


-- ============================================================
-- STEP 3: VALIDATE TARGET BALL CONVERSION
-- ============================================================

SELECT
    COUNT(*) AS total_innings,

    COUNT(target_balls)
        AS innings_with_target_balls,

    COUNT(*) FILTER (
        WHERE target_runs IS NOT NULL
          AND target_balls IS NULL
    ) AS missing_target_balls,

    COUNT(*) FILTER (
        WHERE target_balls <= 0
    ) AS invalid_target_balls,

    MIN(target_balls)
        AS minimum_target_balls,

    MAX(target_balls)
        AS maximum_target_balls

FROM staging.stg_innings;

-- EXPECTED:
-- total_innings:               1326
-- innings_with_target_balls:    656
-- missing_target_balls:           0
-- invalid_target_balls:           0
-- Minimum and maximum: inspect results


-- ============================================================
-- STEP 4: SAMPLE CRICKET OVER CONVERSIONS
-- ============================================================

SELECT
    target_overs,
    target_balls,

    COUNT(*) AS innings_count

FROM staging.stg_innings

WHERE target_overs IS NOT NULL

GROUP BY
    target_overs,
    target_balls

ORDER BY
    target_balls

LIMIT 15;


-- ============================================================
-- MODELLING NOTES
-- ============================================================

-- 1. All original innings fields are preserved.
--
-- 2. target_overs remains TEXT to preserve cricket notation.
--
-- 3. target_balls provides the numeric legal-ball target.
--
-- 4. Missing penalty values are treated as zero only in
--    derived calculations.
--
-- 5. Actual innings scores will be calculated from
--    deliveries and penalty runs in a later analytical model.
--
-- 6. Adjusted chase targets will be handled separately.
--
-- 7. Super Over innings remain separate from regular innings.
--
-- 8. No raw tables have been modified.


-- ============================================================
-- END OF FILE: 02_stg_innings.sql
-- ============================================================
