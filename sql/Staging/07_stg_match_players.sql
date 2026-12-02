
-- ============================================================
-- BBL CRICKET ANALYTICS
-- PHASE 12G: MATCH PLAYERS STAGING
-- ============================================================
-- File: 07_stg_match_players.sql
-- Database: bbl_analytics_db
--
-- Source: raw.match_players
-- Target: staging.stg_match_players
--
-- Grain: match_id + team + player_id
-- Expected rows: 14613
--
-- Purpose:
-- 1. Standardise match-player records
-- 2. Preserve player and match identifiers
-- 3. Preserve roster positions
-- 4. Support team and player analysis
-- 5. Validate match, team and player relationships
--
-- RAW DATA REMAINS UNCHANGED
-- ============================================================


-- ============================================================
-- STEP 1: CREATE STAGING VIEW
-- ============================================================

CREATE OR REPLACE VIEW staging.stg_match_players AS

SELECT

    -- Match identity
    mp.match_id,

    -- Standardised season
    NULLIF(BTRIM(mp.season), '')
        AS season,

    -- Standardised team
    NULLIF(BTRIM(mp.team), '')
        AS team,

    -- Cricsheet player identity
    mp.player_id,

    -- Player name recorded for this match
    NULLIF(BTRIM(mp.player_name_in_match), '')
        AS player_name_in_match,

    -- Original roster position
    mp.roster_list_position,

    -- ========================================================
    -- DERIVED FIELDS
    -- ========================================================

    -- Whether roster position is recorded
    (mp.roster_list_position IS NOT NULL)
        AS has_roster_position,

    -- Whether the match-specific player name is recorded
    (
        NULLIF(BTRIM(mp.player_name_in_match), '')
        IS NOT NULL
    ) AS has_match_player_name

FROM raw.match_players mp;


-- ============================================================
-- STEP 2: VALIDATE STAGING RECORDS
-- ============================================================

SELECT
    COUNT(*) AS total_match_player_records,

    COUNT(DISTINCT (
        match_id,
        team,
        player_id
    )) AS unique_match_player_records,

    COUNT(DISTINCT match_id)
        AS matches_covered,

    COUNT(DISTINCT player_id)
        AS unique_players,

    COUNT(DISTINCT team)
        AS unique_teams,

    COUNT(*) FILTER (
        WHERE NOT has_roster_position
    ) AS missing_roster_positions,

    COUNT(*) FILTER (
        WHERE NOT has_match_player_name
    ) AS missing_player_names,

    MIN(roster_list_position)
        AS minimum_roster_position,

    MAX(roster_list_position)
        AS maximum_roster_position

FROM staging.stg_match_players;


-- ============================================================
-- STEP 3: VALIDATE MATCH AND PLAYER RELATIONSHIPS
-- ============================================================

SELECT

    COUNT(*) FILTER (
        WHERE m.match_id IS NULL
    ) AS invalid_match_references,

    COUNT(*) FILTER (
        WHERE p.player_id IS NULL
    ) AS invalid_player_references,

    COUNT(*) FILTER (
        WHERE m.match_id IS NOT NULL
          AND mp.season IS DISTINCT FROM m.season
    ) AS season_mismatches,

    COUNT(*) FILTER (
        WHERE m.match_id IS NOT NULL
          AND mp.team IS DISTINCT FROM m.team_1
          AND mp.team IS DISTINCT FROM m.team_2
    ) AS invalid_team_assignments

FROM staging.stg_match_players mp

LEFT JOIN staging.stg_matches m
    ON mp.match_id = m.match_id

LEFT JOIN staging.stg_players p
    ON mp.player_id = p.player_id;


-- ============================================================
-- MODELLING NOTES
-- ============================================================

-- 1. Preserve match_id and player_id for reliable joins.
--
-- 2. Preserve roster_list_position as source metadata.
--    Do not assume it identifies a starting XI position.
--
-- 3. Do not merge players based on names.
--
-- 4. Player team membership may change across seasons.
--
-- 5. Use match-specific player assignments when
--    analysing batting, bowling and fielding by team.
--
-- 6. Wicketkeeper roles require separate validation.
--
-- 7. No raw records are modified.


-- ============================================================
-- END OF FILE: 07_stg_match_players.sql
-- ============================================================
