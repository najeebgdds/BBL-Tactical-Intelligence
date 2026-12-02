
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 13E: FIELDING INTELLIGENCE
-- ============================================================
-- File: 05_vw_fielding_intelligence.sql
-- Database: bbl_analytics_db
-- Target: warehouse.vw_fielding_intelligence
--
-- GRAIN:
-- One row per match + innings + fielding player
--
-- PURPOSE:
-- 1. Fielding catches
-- 2. Caught-and-bowled catches
-- 3. Stumpings
-- 4. Run-out involvement and shared credit
-- 5. Substitute fielder contributions
-- 6. Venue, team, season and player analysis
--
-- Raw and staging data remain unchanged.
-- ============================================================


-- ============================================================
-- STEP 1: CREATE VIEW
-- ============================================================

CREATE OR REPLACE VIEW warehouse.vw_fielding_intelligence AS

WITH fielding_events AS (

    -- --------------------------------------------------------
    -- A. RECORDED FIELDING INVOLVEMENTS
    -- --------------------------------------------------------

    SELECT
        f.match_id,
        f.innings_number,
        f.wicket_id,

        f.fielder_id::TEXT AS fielder_id,
        f.fielder_name,

        f.is_catch,
        f.is_stumping,
        f.is_run_out_involvement,

        FALSE AS is_caught_and_bowled,

        COALESCE(
            f.is_substitute_flag,
            FALSE
        ) AS is_substitute,

        COALESCE(
            f.run_out_share,
            0::NUMERIC
        ) AS run_out_share

    FROM staging.stg_wicket_fielders f

    UNION ALL

    -- --------------------------------------------------------
    -- B. CAUGHT-AND-BOWLED
    -- These catches are credited to the bowler.
    -- They are not represented in wicket_fielders.
    -- --------------------------------------------------------

    SELECT
        w.match_id,
        w.innings_number,
        w.wicket_id,

        w.bowler_id::TEXT AS fielder_id,
        w.bowler AS fielder_name,

        TRUE AS is_catch,
        FALSE AS is_stumping,
        FALSE AS is_run_out_involvement,

        TRUE AS is_caught_and_bowled,
        FALSE AS is_substitute,

        0::NUMERIC AS run_out_share

    FROM staging.stg_wickets w

    WHERE w.is_caught_and_bowled = TRUE
),

identified_events AS (

    SELECT
        e.*,

        -- Prefer player IDs over name-only matching.
        -- Unresolved names are explicitly marked.
        CASE
            WHEN NULLIF(
                TRIM(e.fielder_id), ''
            ) IS NOT NULL
            THEN
                'id:' || TRIM(e.fielder_id)

            ELSE
                'unresolved:' ||
                COALESCE(
                    NULLIF(
                        LOWER(TRIM(e.fielder_name)),
                        ''
                    ),
                    'unknown'
                )
        END AS fielding_player_key

    FROM fielding_events e
),

player_summary AS (

    SELECT
        match_id,
        innings_number,
        fielding_player_key,

        MAX(fielder_id) AS fielder_id,
        MAX(fielder_name) AS recorded_fielder_name,

        COUNT(*) AS fielding_involvements,

        -- Ordinary catches recorded against fielders.
        COUNT(*) FILTER (
            WHERE is_catch
              AND NOT is_caught_and_bowled
        ) AS fielder_catches,

        -- Catches taken by the bowler.
        COUNT(*) FILTER (
            WHERE is_caught_and_bowled
        ) AS caught_and_bowled_catches,

        -- Includes caught-and-bowled catches.
        COUNT(*) FILTER (
            WHERE is_catch
        ) AS total_catches,

        COUNT(*) FILTER (
            WHERE is_stumping
        ) AS stumpings,

        COUNT(*) FILTER (
            WHERE is_run_out_involvement
        ) AS run_out_involvements,

        SUM(run_out_share)
            AS run_out_credit,

        COUNT(*) FILTER (
            WHERE is_substitute
        ) AS substitute_involvements,

        COUNT(*) FILTER (
            WHERE is_substitute
              AND is_catch
        ) AS substitute_catches,

        COUNT(*) FILTER (
            WHERE is_substitute
              AND is_run_out_involvement
        ) AS substitute_run_out_involvements

    FROM identified_events

    GROUP BY
        match_id,
        innings_number,
        fielding_player_key
)

SELECT

    -- MATCH INFORMATION
    s.match_id,
    m.season,
    m.match_date,
    m.venue,
    m.match_stage,

    -- INNINGS AND TEAM INFORMATION
    s.innings_number,
    i.is_super_over,

    i.bowling_team AS fielding_team,
    i.batting_team AS opponent_team,

    -- PLAYER IDENTITY
    s.fielding_player_key,
    s.fielder_id,

    COALESCE(
        p.player_name,
        s.recorded_fielder_name
    ) AS fielder_name,

    CASE
        WHEN s.fielder_id IS NOT NULL
         AND p.player_id IS NOT NULL
        THEN 'verified_player_id'

        WHEN s.fielder_id IS NOT NULL
        THEN 'id_not_in_players'

        ELSE 'name_only_unresolved'
    END AS player_identity_status,

    -- FIELDING STATISTICS
    s.fielding_involvements,

    s.fielder_catches,
    s.caught_and_bowled_catches,
    s.total_catches,

    s.stumpings,

    s.run_out_involvements,

    s.run_out_credit,

    -- SUBSTITUTE INVOLVEMENTS
    s.substitute_involvements,
    s.substitute_catches,
    s.substitute_run_out_involvements

FROM player_summary s

JOIN staging.stg_innings i
    ON s.match_id = i.match_id
   AND s.innings_number = i.innings_number

JOIN staging.stg_matches m
    ON s.match_id = m.match_id

LEFT JOIN staging.stg_players p
    ON s.fielder_id = p.player_id;


-- ============================================================
-- STEP 2: VALIDATE FIELDING INTELLIGENCE
-- ============================================================

SELECT

    COUNT(*) AS player_innings_records,

    SUM(fielding_involvements)
        AS total_fielding_involvements,

    SUM(fielder_catches)
        AS recorded_fielder_catches,

    SUM(caught_and_bowled_catches)
        AS caught_and_bowled_catches,

    SUM(total_catches)
        AS all_catches,

    SUM(stumpings)
        AS total_stumpings,

    SUM(run_out_involvements)
        AS run_out_fielder_involvements,

    ROUND(
        SUM(run_out_credit), 2
    ) AS allocated_run_out_credit,

    SUM(substitute_involvements)
        AS substitute_involvements,

    COUNT(*) FILTER (
        WHERE player_identity_status
              <> 'verified_player_id'
    ) AS unverified_player_innings

FROM warehouse.vw_fielding_intelligence;


-- ============================================================
-- STEP 3: VERIFY CAUGHT-AND-BOWLED IS NOT DUPLICATED
-- ============================================================

SELECT

    COUNT(*) AS duplicated_caught_and_bowled_records

FROM staging.stg_wicket_fielders f

JOIN staging.stg_wickets w
    ON f.wicket_id = w.wicket_id

WHERE w.is_caught_and_bowled = TRUE;


-- ============================================================
-- END OF FILE
-- ============================================================
