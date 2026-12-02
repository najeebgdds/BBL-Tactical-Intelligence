
-- ============================================================
-- BBL CRICKET ANALYTICS
-- File: 08_validate_match_outcomes.sql
-- Database: bbl_analytics_db
-- Purpose: Validate match outcomes and Super Overs
-- Source: Cricsheet BBL 2011/12 - 2025/26
-- READ ONLY
-- ============================================================

-- 11G.1: Match outcome overview

SELECT
    (SELECT COUNT(*) FROM raw.matches)
        AS total_matches,

    (SELECT COUNT(*) FROM raw.matches
     WHERE winner IS NULL)
        AS matches_without_winner,

    (SELECT COUNT(*) FROM raw.innings
     WHERE is_super_over = TRUE)
        AS super_over_innings,

    (SELECT COUNT(DISTINCT match_id)
     FROM raw.innings
     WHERE is_super_over = TRUE)
        AS matches_with_super_over,

    (SELECT COUNT(*) FROM raw.innings
     WHERE is_super_over = TRUE
       AND target_runs IS NOT NULL)
        AS super_over_innings_with_target;

-- VERIFIED: 662, 15, 8, 4, 0


-- 11G.3: Investigate matches without a winner

SELECT
    m.match_id,
    m.season,
    m.match_date,
    m.team_1,
    m.team_2,
    m.winner,
    m.outcome_result,
    m.outcome_method,
    m.eliminator_winner,
    m.win_by_runs,
    m.win_by_wickets,

    EXISTS (
        SELECT 1
        FROM raw.innings i
        WHERE i.match_id = m.match_id
          AND i.is_super_over = TRUE
    ) AS has_super_over

FROM raw.matches m
WHERE m.winner IS NULL
ORDER BY m.match_date, m.match_id;

-- VERIFIED:
-- 11 no-result matches
-- 4 tied matches resolved by Super Overs
-- All 4 have an eliminator_winner


-- 11G.4: Validate Super Over scoring

SELECT
    m.match_id,
    m.season,
    m.eliminator_winner,
    i.innings_number,
    i.batting_team,

    COUNT(d.match_id) AS delivery_records,

    COUNT(*) FILTER (
        WHERE d.is_legal_delivery = TRUE
    ) AS legal_balls,

    COALESCE(SUM(d.total_runs), 0)
        + COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
        AS super_over_score

FROM raw.matches m

JOIN raw.innings i
    ON m.match_id = i.match_id

LEFT JOIN raw.deliveries d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number

WHERE i.is_super_over = TRUE

GROUP BY
    m.match_id,
    m.season,
    m.eliminator_winner,
    i.innings_number,
    i.batting_team,
    i.penalty_runs_pre,
    i.penalty_runs_post

ORDER BY m.match_id, i.innings_number;

-- VERIFIED:
-- Match 1023647: Sydney Sixers 22, Brisbane Heat 15
-- Match 1195586: Sydney Sixers 16, Sydney Thunder 15
-- Match 654069: Sydney Sixers 1, Perth Scorchers 4
-- Match 756767: Melbourne Stars 19, Sydney Sixers 9
--
-- All Super Over winners agree with recorded results.
--
-- MODELLING DECISIONS:
-- 1. Preserve original match outcomes.
-- 2. Derive final_winner:
--       COALESCE(winner, eliminator_winner)
-- 3. Preserve tied regulation-match classification.
-- 4. Derive Super Over scores from deliveries.
-- 5. Treat no-result matches separately in win-rate KPIs.
--
-- END OF FILE
