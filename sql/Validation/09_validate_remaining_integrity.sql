
-- ============================================================
-- BBL CRICKET ANALYTICS
-- File: 09_validate_remaining_integrity.sql
-- Database: bbl_analytics_db
-- Purpose: Final integrity and completeness checks
-- READ ONLY
-- ============================================================

-- 11H.1: Remaining match reference integrity

SELECT
    (
        SELECT COUNT(*)
        FROM raw.reviews r
        LEFT JOIN raw.matches m
            ON r.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS invalid_review_matches,

    (
        SELECT COUNT(*)
        FROM raw.replacements r
        LEFT JOIN raw.matches m
            ON r.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS invalid_replacement_matches,

    (
        SELECT COUNT(*)
        FROM raw.match_officials o
        LEFT JOIN raw.matches m
            ON o.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS invalid_official_matches,

    (
        SELECT COUNT(*)
        FROM raw.match_supersubs s
        LEFT JOIN raw.matches m
            ON s.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS invalid_supersub_matches,

    (
        SELECT COUNT(*)
        FROM raw.match_players p
        LEFT JOIN raw.matches m
            ON p.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS invalid_match_player_matches;

-- VERIFIED: 0, 0, 0, 0, 0
-- STATUS: PASS


-- 11H.2: Essential field completeness

SELECT
    (
        SELECT COUNT(*)
        FROM raw.matches
        WHERE season IS NULL
           OR match_date IS NULL
           OR team_1 IS NULL
           OR team_2 IS NULL
    ) AS incomplete_matches,

    (
        SELECT COUNT(*)
        FROM raw.innings
        WHERE batting_team IS NULL
           OR bowling_team IS NULL
    ) AS incomplete_innings,

    (
        SELECT COUNT(*)
        FROM raw.deliveries
        WHERE batter_id IS NULL
           OR bowler_id IS NULL
    ) AS incomplete_deliveries,

    (
        SELECT COUNT(*)
        FROM raw.wickets
        WHERE dismissal_type IS NULL
           OR player_out_id IS NULL
    ) AS incomplete_wickets;

-- VERIFIED: 0, 0, 0, 0
-- STATUS: PASS
--
-- NOTE:
-- These checks cover selected essential columns.
-- Other nullable fields require context-aware
-- handling during staging.
--
-- DECISION:
-- Keep raw tables unchanged.
-- Apply cleaning and transformations in staging.
--
-- END OF FILE
