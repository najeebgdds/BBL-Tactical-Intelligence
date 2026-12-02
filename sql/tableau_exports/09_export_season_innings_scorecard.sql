
-- BBL | Season and Innings Scorecard
-- Expected: 30 rows
-- Uses existing validated warehouse views.

WITH innings AS (
    SELECT
        season,
        innings_number,
        COUNT(*) AS innings_count,
        ROUND(AVG(innings_runs), 2) AS avg_team_score,
        ROUND(AVG(team_wickets_lost), 2)
            AS avg_team_wickets_lost
    FROM warehouse.vw_innings_summary
    WHERE is_super_over = FALSE
      AND innings_number IN (1, 2)
    GROUP BY season, innings_number
),

batting AS (
    SELECT
        season,
        innings_number,
        ROUND(
            100.0 * SUM(runs_scored)
            / NULLIF(SUM(balls_faced), 0), 2
        ) AS batting_strike_rate,

        ROUND(
            1.0 * SUM(runs_scored)
            / NULLIF(COUNT(*) FILTER (WHERE is_out), 0),
            2
        ) AS batting_average,

        COUNT(*) FILTER (
            WHERE runs_scored BETWEEN 50 AND 99
        ) AS fifties,

        COUNT(*) FILTER (
            WHERE runs_scored >= 100
        ) AS centuries

    FROM warehouse.vw_batter_innings_stats
    WHERE is_super_over = FALSE
      AND innings_number IN (1, 2)
    GROUP BY season, innings_number
),

bowling AS (
    SELECT
        season,
        innings_number,

        SUM(wickets) AS bowler_wickets,

        ROUND(
            6.0 * SUM(runs_conceded)
            / NULLIF(SUM(legal_balls), 0), 2
        ) AS bowling_economy,

        ROUND(
            1.0 * SUM(runs_conceded)
            / NULLIF(SUM(wickets), 0), 2
        ) AS bowling_average,

        ROUND(
            100.0 * SUM(dot_balls)
            / NULLIF(SUM(legal_balls), 0), 2
        ) AS scoreless_ball_pct

    FROM warehouse.vw_bowler_innings_stats
    WHERE is_super_over = FALSE
      AND innings_number IN (1, 2)
    GROUP BY season, innings_number
)

SELECT
    i.season,
    i.innings_number,

    CASE
        WHEN i.innings_number = 1
        THEN 'First innings'
        ELSE 'Second innings'
    END AS innings_label,

    i.innings_count,
    i.avg_team_score,
    i.avg_team_wickets_lost,

    b.batting_strike_rate,
    b.batting_average,
    b.fifties,
    b.centuries,

    w.bowler_wickets,
    w.bowling_economy,
    w.bowling_average,
    w.scoreless_ball_pct

FROM innings i
JOIN batting b
    USING (season, innings_number)
JOIN bowling w
    USING (season, innings_number)

ORDER BY i.season, i.innings_number;
