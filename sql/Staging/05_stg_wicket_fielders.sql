
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12E: WICKET FIELDERS STAGING
-- File: 05_stg_wicket_fielders.sql
-- Database: bbl_analytics_db
--
-- Source:
-- raw.wicket_fielders
-- staging.stg_wickets
--
-- Target: staging.stg_wicket_fielders
-- Grain: wicket_id + fielder_number
-- Expected rows: 6161
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_wicket_fielders AS

SELECT
    -- Original identifiers
    f.wicket_id,
    f.fielder_number,

    -- Fielder identity
    NULLIF(BTRIM(f.fielder_name), '')
        AS fielder_name,
    f.fielder_id,

    -- Original substitute flag
    f.is_substitute,

    -- Wicket context
    w.match_id,
    w.innings_number,
    w.over_number,
    w.delivery_in_over,
    w.dismissal_type,
    w.recorded_fielder_count,

    -- Classification
    CASE
        WHEN w.dismissal_type = 'caught'
            THEN 'catch'
        WHEN w.dismissal_type = 'stumped'
            THEN 'stumping'
        WHEN w.dismissal_type = 'run out'
            THEN 'run_out_involvement'
        ELSE 'other'
    END AS contribution_type,

    -- Catch indicator
    (w.dismissal_type = 'caught')
        AS is_catch,

    -- Stumping indicator
    (w.dismissal_type = 'stumped')
        AS is_stumping,

    -- Run-out participation
    (w.dismissal_type = 'run out')
        AS is_run_out_involvement,

    -- Substitute indicator
    COALESCE(f.is_substitute, FALSE)
        AS is_substitute_flag,

    -- Run-out contribution share
    -- Each recorded fielder receives an equal share.
    -- This is an analytical allocation, not an
    -- official measure of individual run-out credit.
    CASE
        WHEN w.dismissal_type = 'run out'
         AND w.recorded_fielder_count > 0
        THEN
            1.0 / w.recorded_fielder_count
        ELSE NULL
    END AS run_out_share

FROM raw.wicket_fielders f

JOIN staging.stg_wickets w
    ON f.wicket_id = w.wicket_id;


-- ============================================================
-- STEP 2: VALIDATE FIELDING STAGING
-- ============================================================

SELECT
    COUNT(*) AS total_fielder_involvements,

    COUNT(DISTINCT (wicket_id, fielder_number))
        AS unique_fielder_involvements,

    COUNT(*) FILTER (
        WHERE is_catch
    ) AS catches,

    COUNT(*) FILTER (
        WHERE is_stumping
    ) AS stumpings,

    COUNT(*) FILTER (
        WHERE is_run_out_involvement
    ) AS run_out_involvements,

    ROUND(
        SUM(run_out_share), 2
    ) AS total_run_out_shares,

    COUNT(*) FILTER (
        WHERE is_substitute_flag
    ) AS substitute_involvements,

    COUNT(*) FILTER (
        WHERE contribution_type = 'other'
    ) AS unclassified_involvements

FROM staging.stg_wicket_fielders;

-- ============================================================
-- END OF FILE
-- ============================================================
