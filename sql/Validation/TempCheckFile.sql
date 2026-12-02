
-- Step 11E: Inspect innings table structure

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'innings'
ORDER BY ordinal_position;



-- =====================================================
-- Step 11E: Innings Scoring and Overs Validation
-- =====================================================

WITH delivery_summary AS (
    SELECT
        match_id,
        innings_number,
        COUNT(*) AS delivery_records,
        COUNT(DISTINCT over_number) AS overs_calculated,
        SUM(total_runs) AS delivery_runs
    FROM raw.deliveries
    GROUP BY match_id, innings_number
)

SELECT
    COUNT(*) AS total_innings,

    COUNT(*) FILTER (
        WHERE d.match_id IS NULL
    ) AS innings_without_deliveries,

    COUNT(*) FILTER (
        WHERE i.overs_recorded IS DISTINCT FROM
              COALESCE(d.overs_calculated, 0)
    ) AS overs_mismatches,

    COUNT(*) FILTER (
        WHERE COALESCE(i.penalty_runs_pre, 0) <> 0
    ) AS innings_with_pre_penalties,

    COUNT(*) FILTER (
        WHERE COALESCE(i.penalty_runs_post, 0) <> 0
    ) AS innings_with_post_penalties,

    SUM(
        COALESCE(d.delivery_runs, 0)
        + COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
    ) AS total_runs_including_penalties

FROM raw.innings i

LEFT JOIN delivery_summary d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number;

-- Let's identify exactly which innings contain penalties.

-- Step 11E.1: Investigate penalty-run records

SELECT
    i.match_id,
    i.innings_number,
    i.batting_team,
    i.is_super_over,
    i.penalty_runs_pre,
    i.penalty_runs_post,
    SUM(d.total_runs) AS delivery_runs,
    SUM(d.total_runs)
        + COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
        AS innings_total_runs
FROM raw.innings i
JOIN raw.deliveries d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number
WHERE COALESCE(i.penalty_runs_pre, 0) <> 0
   OR COALESCE(i.penalty_runs_post, 0) <> 0
GROUP BY
    i.match_id,
    i.innings_number,
    i.batting_team,
    i.is_super_over,
    i.penalty_runs_pre,
    i.penalty_runs_post
ORDER BY i.match_id, i.innings_number;

-- Cross-check innings scores against targets

-- Step 11E.2: Investigate penalty matches and targets

SELECT
    i.match_id,
    i.innings_number,
    i.batting_team,
    SUM(d.total_runs) AS delivery_runs,
    COALESCE(i.penalty_runs_pre, 0) AS penalty_pre,
    COALESCE(i.penalty_runs_post, 0) AS penalty_post,
    SUM(d.total_runs)
        + COALESCE(i.penalty_runs_pre, 0)
        + COALESCE(i.penalty_runs_post, 0)
        AS calculated_score,
    i.target_runs
FROM raw.innings i
JOIN raw.deliveries d
    ON i.match_id = d.match_id
   AND i.innings_number = d.innings_number
WHERE i.match_id IN ('1269656', '1386128')
GROUP BY
    i.match_id,
    i.innings_number,
    i.batting_team,
    i.penalty_runs_pre,
    i.penalty_runs_post,
    i.target_runs
ORDER BY i.match_id, i.innings_number;



-- Step 11E.3: Validate chase targets

WITH innings_scores AS (
    SELECT
        i.match_id,
        i.innings_number,
        i.target_runs,
        SUM(d.total_runs)
            + COALESCE(i.penalty_runs_pre, 0)
            + COALESCE(i.penalty_runs_post, 0)
            AS calculated_score
    FROM raw.innings i
    JOIN raw.deliveries d
        ON i.match_id = d.match_id
       AND i.innings_number = d.innings_number
    WHERE i.is_super_over = FALSE
    GROUP BY
        i.match_id,
        i.innings_number,
        i.target_runs,
        i.penalty_runs_pre,
        i.penalty_runs_post
),
target_checks AS (
    SELECT
        first_i.match_id,
        first_i.calculated_score + 1 AS expected_target,
        second_i.target_runs AS actual_target
    FROM innings_scores first_i
    JOIN innings_scores second_i
        ON first_i.match_id = second_i.match_id
    WHERE first_i.innings_number = 1
      AND second_i.innings_number = 2
)

SELECT
    COUNT(*) AS matches_checked,

    COUNT(*) FILTER (
        WHERE actual_target = expected_target
    ) AS targets_matched,

    COUNT(*) FILTER (
        WHERE actual_target <> expected_target
    ) AS targets_different,

    COUNT(*) FILTER (
        WHERE actual_target IS NULL
    ) AS missing_chase_targets
FROM target_checks;


-- Step 11E.4: Identify adjusted or unusual targets

WITH innings_scores AS (
    SELECT
        i.match_id,
        i.innings_number,
        i.target_runs,
        i.target_overs,
        SUM(d.total_runs)
          + COALESCE(i.penalty_runs_pre, 0)
          + COALESCE(i.penalty_runs_post, 0)
          AS calculated_score
    FROM raw.innings i
    JOIN raw.deliveries d
      ON i.match_id = d.match_id
     AND i.innings_number = d.innings_number
    WHERE i.is_super_over = FALSE
    GROUP BY
        i.match_id,
        i.innings_number,
        i.target_runs,
        i.target_overs,
        i.penalty_runs_pre,
        i.penalty_runs_post
)
SELECT
    a.match_id,
    a.calculated_score AS first_innings_score,
    a.calculated_score + 1 AS expected_target,
    b.target_runs AS actual_target,
    b.target_runs - (a.calculated_score + 1)
        AS target_difference,
    b.target_overs
FROM innings_scores a
JOIN innings_scores b
  ON a.match_id = b.match_id
WHERE a.innings_number = 1
  AND b.innings_number = 2
  AND b.target_runs <> a.calculated_score + 1
ORDER BY ABS(
    b.target_runs - (a.calculated_score + 1)
) DESC;



-- =====================================================
-- BBL Analytics
-- Step 11F.1: Inspect wicket-related table structures
-- =====================================================

SELECT
    table_name,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND (
       table_name IN ('wickets', 'wicket_fielders')
       OR (
           table_name = 'deliveries'
           AND (
               column_name ILIKE '%wicket%'
               OR column_name ILIKE '%dismiss%'
               OR column_name ILIKE '%legal%'
           )
       )
  )
ORDER BY
    table_name,
    ordinal_position;



-- =====================================================
-- BBL Analytics
-- Step 11F.2: Validate wicket counts per delivery
-- =====================================================

WITH wicket_summary AS (
    SELECT
        match_id,
        innings_number,
        over_number,
        delivery_in_over,
        COUNT(*) AS actual_wickets
    FROM raw.wickets
    GROUP BY
        match_id,
        innings_number,
        over_number,
        delivery_in_over
)

SELECT
    COUNT(*) AS deliveries_checked,

    SUM(COALESCE(d.wicket_count, 0))
        AS recorded_wicket_events,

    SUM(COALESCE(w.actual_wickets, 0))
        AS actual_wicket_records,

    COUNT(*) FILTER (
        WHERE d.wicket_count IS DISTINCT FROM
              COALESCE(w.actual_wickets, 0)
    ) AS wicket_count_mismatches,

    COUNT(*) FILTER (
        WHERE d.wicket_count > 1
    ) AS multiple_wicket_deliveries,

    COUNT(*) FILTER (
        WHERE d.wicket_count IS NULL
    ) AS null_wicket_counts

FROM raw.deliveries d

LEFT JOIN wicket_summary w
    ON d.match_id = w.match_id
   AND d.innings_number = w.innings_number
   AND d.over_number = w.over_number
   AND d.delivery_in_over = w.delivery_in_over;


-- =====================================================
-- Step 11F.3: Investigate multiple-wicket deliveries
-- =====================================================

SELECT
    d.match_id,
    d.innings_number,
    d.over_number,
    d.delivery_in_over,
    d.wicket_count,
    w.wicket_number,
    w.dismissal_type,
    w.player_out,
    w.bowler,
    w.fielder_count

FROM raw.deliveries d

JOIN raw.wickets w
    ON d.match_id = w.match_id
   AND d.innings_number = w.innings_number
   AND d.over_number = w.over_number
   AND d.delivery_in_over = w.delivery_in_over

WHERE d.wicket_count > 1

ORDER BY
    d.match_id,
    d.innings_number,
    d.over_number,
    d.delivery_in_over,
    w.wicket_number;

-- Step 11F.4: Examine dismissal classifications

SELECT
    dismissal_type,
    COUNT(*) AS total_events,

    COUNT(*) FILTER (
        WHERE dismissal_type <> 'retired hurt'
    ) AS team_wickets,

    COUNT(*) FILTER (
        WHERE dismissal_type IN (
            'bowled',
            'caught',
            'caught and bowled',
            'lbw',
            'stumped',
            'hit wicket'
        )
    ) AS bowler_credited_wickets

FROM raw.wickets
GROUP BY dismissal_type
ORDER BY total_events DESC;


-- =====================================================
-- BBL Analytics
-- Step 11F.5: Validate Fielder Involvement Counts
-- =====================================================

WITH fielders_by_wicket AS (
    SELECT
        wicket_id,
        COUNT(*) AS actual_fielders
    FROM raw.wicket_fielders
    GROUP BY wicket_id
)

SELECT
    COUNT(*) AS total_wicket_events,

    SUM(COALESCE(w.fielder_count, 0))
        AS recorded_fielder_involvements,

    SUM(COALESCE(f.actual_fielders, 0))
        AS actual_fielder_involvements,

    COUNT(*) FILTER (
        WHERE w.fielder_count IS DISTINCT FROM
              COALESCE(f.actual_fielders, 0)
    ) AS fielder_count_mismatches,

    COUNT(*) FILTER (
        WHERE COALESCE(f.actual_fielders, 0) > 1
    ) AS multiple_fielder_events,

    COUNT(*) FILTER (
        WHERE w.fielder_count IS NULL
    ) AS null_fielder_counts

FROM raw.wickets w
LEFT JOIN fielders_by_wicket f
    ON w.wicket_id = f.wicket_id;



-- =====================================================
-- BBL Analytics
-- Step 11F.6: Multiple-Fielder Dismissal Analysis
-- =====================================================

SELECT
    dismissal_type,

    COUNT(*) AS multiple_fielder_events,

    SUM(fielder_count) AS total_fielder_involvements,

    MIN(fielder_count) AS minimum_fielders,

    MAX(fielder_count) AS maximum_fielders

FROM raw.wickets

WHERE fielder_count > 1

GROUP BY dismissal_type

ORDER BY multiple_fielder_events DESC;


-- Step 11F.7: Run-out fielder involvement distribution

SELECT
    fielder_count,
    COUNT(*) AS run_out_events
FROM raw.wickets
WHERE dismissal_type = 'run out'
GROUP BY fielder_count
ORDER BY fielder_count;


-- Step 11F.8: Fielding contribution coverage

SELECT
    dismissal_type,
    COUNT(*) AS dismissal_events,

    COUNT(*) FILTER (
        WHERE fielder_count = 0
    ) AS no_recorded_fielder,

    COUNT(*) FILTER (
        WHERE fielder_count = 1
    ) AS single_fielder_events,

    COUNT(*) FILTER (
        WHERE fielder_count > 1
    ) AS multiple_fielder_events,

    SUM(fielder_count) AS total_fielder_involvements

FROM raw.wickets

WHERE dismissal_type IN (
    'caught',
    'caught and bowled',
    'run out',
    'stumped'
)

GROUP BY dismissal_type
ORDER BY dismissal_events DESC;


-- =====================================================
-- BBL Analytics
-- Step 11G.1: Match Outcomes and Super Over Overview
-- =====================================================

SELECT
    (SELECT COUNT(*)
     FROM raw.matches)
        AS total_matches,

    (SELECT COUNT(*)
     FROM raw.matches
     WHERE winner IS NULL)
        AS matches_without_winner,

    (SELECT COUNT(*)
     FROM raw.innings
     WHERE is_super_over = TRUE)
        AS super_over_innings,

    (SELECT COUNT(DISTINCT match_id)
     FROM raw.innings
     WHERE is_super_over = TRUE)
        AS matches_with_super_over,

    (SELECT COUNT(*)
     FROM raw.innings
     WHERE is_super_over = TRUE
       AND target_runs IS NOT NULL)
        AS super_over_innings_with_target;


-- =====================================================
-- BBL Analytics
-- Step 11G.2: Inspect Match Outcome Structure
-- =====================================================

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'matches'
ORDER BY ordinal_position;


-- =====================================================
-- BBL Analytics
-- Step 11G.3: Investigate Matches Without a Winner
-- =====================================================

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



-- =====================================================
-- BBL Analytics
-- Step 11G.4: Validate Super Over Innings
-- =====================================================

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

    SUM(d.total_runs)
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

ORDER BY
    m.match_id,
    i.innings_number;


-- =====================================================
-- BBL Analytics
-- Step 11H.1: Remaining Match Reference Integrity
-- =====================================================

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


-- =====================================================
-- BBL Analytics
-- Step 11H.2: Essential Field Completeness
-- =====================================================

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



-- =====================================================
-- BBL Analytics
-- Step 12B.1: Validate target_overs notation
-- =====================================================

SELECT
    COUNT(*) AS total_innings,

    COUNT(*) FILTER (
        WHERE target_overs IS NOT NULL
    ) AS innings_with_target_overs,

    COUNT(*) FILTER (
        WHERE target_runs IS NOT NULL
          AND target_overs IS NULL
    ) AS targets_missing_overs,

    COUNT(*) FILTER (
        WHERE target_overs IS NOT NULL
          AND target_overs !~ '^[0-9]+(\.[0-9])?$'
    ) AS invalid_overs_format,

    COUNT(*) FILTER (
        WHERE target_overs ~ '^[0-9]+\.[6-9]$'
    ) AS invalid_ball_digits,

    COUNT(*) FILTER (
        WHERE target_overs IS NOT NULL
          AND target_runs IS NULL
    ) AS overs_without_target

FROM staging.stg_innings;



-- =====================================================
-- BBL Analytics
-- Step 12C.1: Inspect Delivery Table Structure
-- =====================================================

SELECT
    ordinal_position,
    column_name,
    data_type,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'deliveries'
ORDER BY ordinal_position;



-- Step 12F.1: Inspect player table structure

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'players'
ORDER BY ordinal_position;



-- =====================================================
-- BBL Analytics
-- Step 12G.1: Inspect Match Players Structure
-- =====================================================

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'match_players'
ORDER BY ordinal_position;



-- =====================================================
-- BBL Analytics
-- Step 12H.1: Inspect Powerplay Table Structure
-- =====================================================

SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name = 'powerplays'
ORDER BY ordinal_position;



-- Inspect all remaining staging source tables together

SELECT
    table_name,
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'raw'
  AND table_name IN (
      'reviews',
      'replacements',
      'match_officials',
      'match_supersubs'
  )
ORDER BY
    CASE table_name
        WHEN 'reviews' THEN 1
        WHEN 'replacements' THEN 2
        WHEN 'match_officials' THEN 3
        WHEN 'match_supersubs' THEN 4
    END,
    ordinal_position;



-- =====================================================
-- BBL Analytics: Final Four Staging Validation
-- =====================================================

WITH checks AS (

    SELECT
        'reviews' AS table_name,
        205 AS expected_rows,
        135 AS expected_matches,
        COUNT(*) AS actual_rows,
        COUNT(DISTINCT (
            match_id, innings_number,
            over_number, delivery_in_over
        )) AS unique_rows,
        COUNT(DISTINCT match_id) AS actual_matches
    FROM staging.stg_reviews

    UNION ALL

    SELECT
        'replacements',
        76,
        68,
        COUNT(*),
        COUNT(DISTINCT (
            match_id, innings_number, over_number,
            delivery_in_over, replacement_type,
            event_number
        )),
        COUNT(DISTINCT match_id)
    FROM staging.stg_replacements

    UNION ALL

    SELECT
        'match_officials',
        3232,
        662,
        COUNT(*),
        COUNT(DISTINCT (
            match_id, official_role, official_position
        )),
        COUNT(DISTINCT match_id)
    FROM staging.stg_match_officials

    UNION ALL

    SELECT
        'match_supersubs',
        42,
        40,
        COUNT(*),
        COUNT(DISTINCT (match_id, team)),
        COUNT(DISTINCT match_id)
    FROM staging.stg_match_supersubs
)

SELECT
    table_name,
    expected_rows,
    actual_rows,
    unique_rows,
    actual_matches,

    CASE
        WHEN actual_rows = expected_rows
         AND unique_rows = expected_rows
         AND actual_matches = expected_matches
        THEN 'PASS'
        ELSE 'CHECK'
    END AS status

FROM checks
ORDER BY table_name;
