
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12F: PLAYERS STAGING
-- ============================================================
-- File: 06_stg_players.sql
-- Database: bbl_analytics_db
--
-- Source: raw.players
-- Target: staging.stg_players
--
-- Grain: One row per player_id
-- Expected rows: 534
--
-- Purpose:
-- 1. Standardise player names
-- 2. Preserve Cricsheet player IDs
-- 3. Preserve name variant information
-- 4. Identify roster and fielder-only players
--
-- RAW DATA REMAINS UNCHANGED
-- ============================================================


-- ============================================================
-- STEP 1: CREATE STAGING VIEW
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_players AS

SELECT

    -- Original Cricsheet player ID
    p.player_id,

    -- Standardised player name
    NULLIF(BTRIM(p.player_name), '')
        AS player_name,

    -- Preserve original name variants JSON
    p.name_variants_json,

    -- Original roster indicator
    p.seen_in_team_roster,

    -- ========================================================
    -- DERIVED FIELDS
    -- ========================================================

    -- Player appeared in a recorded team roster
    (p.seen_in_team_roster = TRUE)
        AS is_roster_player,

    -- Player identified only through fielding records
    (p.seen_in_team_roster = FALSE)
        AS is_fielder_only,

    -- Player source classification
    CASE
        WHEN p.seen_in_team_roster = TRUE
            THEN 'roster_player'

        WHEN p.seen_in_team_roster = FALSE
            THEN 'fielder_only'

        ELSE 'unknown'
    END AS player_source_category

FROM raw.players p;


-- ============================================================
-- STEP 2: VALIDATE PLAYERS STAGING
-- ============================================================

SELECT

    COUNT(*) AS total_players,

    COUNT(DISTINCT player_id)
        AS unique_player_ids,

    COUNT(*) FILTER (
        WHERE is_roster_player
    ) AS roster_players,

    COUNT(*) FILTER (
        WHERE is_fielder_only
    ) AS fielder_only_players,

    COUNT(*) FILTER (
        WHERE player_source_category = 'unknown'
    ) AS unknown_player_categories,

    COUNT(*) FILTER (
        WHERE player_name IS NULL
    ) AS missing_player_names

FROM staging.stg_players;


-- ============================================================
-- STEP 3: CHECK PLAYER NAME UNIQUENESS
-- ============================================================
-- Multiple player IDs may share the same display name.
-- Player IDs, not names, are our reliable join keys.

SELECT
    player_name,
    COUNT(*) AS player_id_count

FROM staging.stg_players

WHERE player_name IS NOT NULL

GROUP BY player_name

HAVING COUNT(*) > 1

ORDER BY player_id_count DESC, player_name;


-- ============================================================
-- MODELLING NOTES
-- ============================================================

-- 1. Cricsheet player_id is our primary join identifier.
--
-- 2. Player names are standardised using BTRIM.
--
-- 3. Original name variants JSON is preserved.
--
-- 4. Three fielder-only players were identified
--    during the original extraction.
--
-- 5. Do not merge players based only on matching names.
--
-- 6. Batting styles, bowling styles and wicketkeeper
--    roles require additional verified information.
--
-- 7. Raw player records remain unchanged.


-- ============================================================
-- END OF FILE: 06_stg_players.sql
-- ============================================================
