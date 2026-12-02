
-- ===================================================
-- BBL: VENUE INTELLIGENCE PREVIEW
-- Uses existing warehouse view - no new view needed
-- ===================================================

SELECT
    venue,

    COUNT(*) AS matches_played,

    COUNT(*) FILTER (
        WHERE batting_first_won_regulation IS TRUE
    ) AS defending_wins,

    COUNT(*) FILTER (
        WHERE chasing_won_regulation IS TRUE
    ) AS chasing_wins,

    COUNT(*) FILTER (
        WHERE match_decision_type = 'super_over'
    ) AS super_over_decisions,

    COUNT(*) FILTER (
        WHERE is_no_result
    ) AS no_results,

    COUNT(*) FILTER (
        WHERE toss_winner = final_winner
          AND final_winner IS NOT NULL
    ) AS toss_winner_match_wins,

    ROUND(
        AVG(first_innings_runs), 2
    ) AS avg_first_innings_score,

    ROUND(
        AVG(second_innings_runs), 2
    ) AS avg_second_innings_score,

    MAX(first_innings_runs)
        AS highest_first_innings_score,

    MAX(second_innings_runs)
        AS highest_second_innings_score

FROM warehouse.vw_match_summary

GROUP BY venue

ORDER BY matches_played DESC;
