
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 08
-- TEAM SEASON PERFORMANCE
--
-- Source: warehouse.vw_match_summary
-- Output: bbl_team_season_performance.csv
--
-- One row per team per season.
-- Regular-season matches only.
--
-- Ranking based on observed win percentage.
-- NOT official BBL ladder position.
-- =====================================================

WITH team_matches AS (

    SELECT
        m.match_id,
        m.season,
        t.team,

        CASE
            WHEN m.final_winner = t.team
            THEN 1 ELSE 0
        END AS win_flag,

        CASE
            WHEN m.final_winner IS NOT NULL
             AND m.final_winner <> t.team
            THEN 1 ELSE 0
        END AS loss_flag,

        CASE
            WHEN m.final_winner IS NULL
            THEN 1 ELSE 0
        END AS no_result_flag

    FROM warehouse.vw_match_summary m

    CROSS JOIN LATERAL (
        VALUES (m.team_1), (m.team_2)
    ) AS t(team)

    WHERE m.match_stage IS NULL
),

team_totals AS (

    SELECT
        season,
        team,

        COUNT(*) AS matches_played,
        SUM(win_flag) AS wins,
        SUM(loss_flag) AS losses,
        SUM(no_result_flag) AS no_results

    FROM team_matches
    GROUP BY season, team
),

performance AS (

    SELECT
        *,

        ROUND(
            100.0 * wins
            / NULLIF(wins + losses, 0),
            2
        ) AS win_rate_pct

    FROM team_totals
)

SELECT
    season,
    team,
    matches_played,
    wins,
    losses,
    no_results,
    win_rate_pct,

    ROW_NUMBER() OVER (
        PARTITION BY season
        ORDER BY
            win_rate_pct DESC NULLS LAST,
            wins DESC,
            team ASC
    ) AS season_rank

FROM performance

ORDER BY season, season_rank;
