
-- =====================================================
-- BBL ANALYTICS
-- TempCheckFile for verifications
-- PHASE 13D.1: POWERPLAY BOUNDARY VALIDATION
-- =====================================================

WITH boundaries AS (
    SELECT
        match_id,
        innings_number,
        start_position,
        end_position,

        SPLIT_PART(start_position, '.', 1)::INTEGER
            AS start_over,

        SPLIT_PART(start_position, '.', 2)::INTEGER
            AS start_ball,

        SPLIT_PART(end_position, '.', 1)::INTEGER
            AS end_over,

        SPLIT_PART(end_position, '.', 2)::INTEGER
            AS end_ball

    FROM staging.stg_powerplays
),

validated AS (
    SELECT
        b.*,

        EXISTS (
            SELECT 1
            FROM staging.stg_deliveries d
            WHERE d.match_id = b.match_id
              AND d.innings_number = b.innings_number
              AND d.over_number = b.start_over
              AND d.delivery_in_over = b.start_ball
        ) AS start_found,

        EXISTS (
            SELECT 1
            FROM staging.stg_deliveries d
            WHERE d.match_id = b.match_id
              AND d.innings_number = b.innings_number
              AND d.over_number = b.end_over
              AND d.delivery_in_over = b.end_ball
        ) AS end_found

    FROM boundaries b
)

SELECT
    COUNT(*) AS total_powerplays,

    COUNT(*) FILTER (
        WHERE NOT start_found
    ) AS missing_start_events,

    COUNT(*) FILTER (
        WHERE NOT end_found
    ) AS missing_end_events,

    COUNT(*) FILTER (
        WHERE (start_over, start_ball)
            > (end_over, end_ball)
    ) AS reversed_boundaries,

    COUNT(*) FILTER (
        WHERE start_ball > 6 OR end_ball > 6
    ) AS extra_delivery_positions

FROM validated;



-- =====================================================
-- BBL ANALYTICS
-- STEP 13D.2: INVESTIGATE MISSING POWERPLAY END
-- =====================================================

WITH boundaries AS (
    SELECT
        match_id,
        innings_number,
        start_position,
        end_position,
        SPLIT_PART(end_position, '.', 1)::INTEGER
            AS end_over,
        SPLIT_PART(end_position, '.', 2)::INTEGER
            AS end_ball
    FROM staging.stg_powerplays
),

missing_end AS (
    SELECT b.*
    FROM boundaries b
    WHERE NOT EXISTS (
        SELECT 1
        FROM staging.stg_deliveries d
        WHERE d.match_id = b.match_id
          AND d.innings_number = b.innings_number
          AND d.over_number = b.end_over
          AND d.delivery_in_over = b.end_ball
    )
)

SELECT
    p.match_id,
    p.innings_number,
    p.start_position,
    p.end_position,

    -- Last event recorded in the innings
    last_ball.actual_delivery
        AS last_innings_delivery,

    -- Nearest event before the missing boundary
    previous_ball.actual_delivery
        AS previous_available_delivery,

    -- Nearest event after the missing boundary
    next_ball.actual_delivery
        AS next_available_delivery

FROM missing_end p

LEFT JOIN LATERAL (
    SELECT actual_delivery
    FROM staging.stg_deliveries d
    WHERE d.match_id = p.match_id
      AND d.innings_number = p.innings_number
    ORDER BY over_number DESC, delivery_in_over DESC
    LIMIT 1
) last_ball ON TRUE

LEFT JOIN LATERAL (
    SELECT actual_delivery
    FROM staging.stg_deliveries d
    WHERE d.match_id = p.match_id
      AND d.innings_number = p.innings_number
      AND (d.over_number, d.delivery_in_over)
          < (p.end_over, p.end_ball)
    ORDER BY over_number DESC, delivery_in_over DESC
    LIMIT 1
) previous_ball ON TRUE

LEFT JOIN LATERAL (
    SELECT actual_delivery
    FROM staging.stg_deliveries d
    WHERE d.match_id = p.match_id
      AND d.innings_number = p.innings_number
      AND (d.over_number, d.delivery_in_over)
          > (p.end_over, p.end_ball)
    ORDER BY over_number, delivery_in_over
    LIMIT 1
) next_ball ON TRUE;





-- CHECK 1: Compare RAW and STAGING Powerplay records
-- Match: 1386099, innings 2

SELECT
    'RAW' AS source,
    match_id,
    innings_number,
    start_position,
    end_position
FROM raw.powerplays
WHERE match_id = '1386099'
  AND innings_number = 2

UNION ALL

SELECT
    'STAGING' AS source,
    match_id,
    innings_number,
    start_position,
    end_position
FROM staging.stg_powerplays
WHERE match_id = '1386099'
  AND innings_number = 2

ORDER BY source, start_position;


-- CHECK 2: Examine deliveries around the Power Surge

SELECT
    over_number,
    MIN(delivery_in_over) AS first_delivery,
    MAX(delivery_in_over) AS last_delivery,
    COUNT(*) AS delivery_events,
    SUM(legal_ball_flag) AS legal_balls

FROM staging.stg_deliveries

WHERE match_id = '1386099'
  AND innings_number = 2
  AND over_number BETWEEN 14 AND 18

GROUP BY over_number
ORDER BY over_number;



-- =====================================================
-- BBL ANALYTICS
-- STEP 13E.1: FIELDING SCHEMA CHECK
-- =====================================================

SELECT
    table_name,
    STRING_AGG(
        column_name,
        ', ' ORDER BY ordinal_position
    ) AS available_columns

FROM information_schema.columns

WHERE table_schema = 'staging'
  AND table_name IN (
      'stg_wicket_fielders',
      'stg_wickets',
      'stg_players'
  )

GROUP BY table_name
ORDER BY table_name;



-- =====================================================
-- BBL ANALYTICS
-- HAT-TRICK INVESTIGATION
-- STEP 14C.1
-- =====================================================

-- CHECK 1: Bowler-credited wickets on illegal balls

SELECT
    w.dismissal_type,
    d.is_wide,
    d.is_no_ball,
    COUNT(*) AS wickets

FROM staging.stg_wickets w

JOIN staging.stg_deliveries d
    ON w.match_id = d.match_id
   AND w.innings_number = d.innings_number
   AND w.over_number = d.over_number
   AND w.delivery_in_over = d.delivery_in_over

WHERE w.is_bowler_wicket = TRUE
  AND d.legal_ball_flag = 0

GROUP BY
    w.dismissal_type,
    d.is_wide,
    d.is_no_ball

ORDER BY wickets DESC;


-- =====================================================
-- CHECK 2: Find candidate hat-trick sequences
-- =====================================================

WITH wicket_events AS (

    SELECT
        match_id,
        innings_number,
        over_number,
        delivery_in_over,

        COUNT(*) FILTER (
            WHERE is_bowler_wicket
        ) AS bowler_wickets,

        STRING_AGG(
            player_out,
            ', ' ORDER BY wicket_number
        ) FILTER (
            WHERE is_bowler_wicket
        ) AS victims

    FROM staging.stg_wickets

    GROUP BY
        match_id,
        innings_number,
        over_number,
        delivery_in_over
),

bowler_deliveries AS (

    SELECT
        d.match_id,
        d.innings_number,
        d.bowler_id,
        d.bowler,
        d.over_number,
        d.delivery_in_over,
        d.actual_delivery,
        d.legal_ball_flag,

        COALESCE(w.bowler_wickets, 0)
            AS bowler_wickets,

        w.victims

    FROM staging.stg_deliveries d

    JOIN staging.stg_innings i
        ON d.match_id = i.match_id
       AND d.innings_number = i.innings_number

    LEFT JOIN wicket_events w
        ON d.match_id = w.match_id
       AND d.innings_number = w.innings_number
       AND d.over_number = w.over_number
       AND d.delivery_in_over = w.delivery_in_over

    WHERE i.is_super_over = FALSE

      -- Legal deliveries plus any illegal event
      -- with a bowler-credited dismissal.
      AND (
          d.legal_ball_flag = 1
          OR COALESCE(w.bowler_wickets, 0) > 0
      )
),

sequences AS (

    SELECT
        b.*,

        LAG(bowler_wickets, 1) OVER win
            AS previous_wicket_1,

        LAG(bowler_wickets, 2) OVER win
            AS previous_wicket_2,

        LAG(actual_delivery, 1) OVER win
            AS previous_ball_1,

        LAG(actual_delivery, 2) OVER win
            AS previous_ball_2,

        LAG(victims, 1) OVER win
            AS previous_victim_1,

        LAG(victims, 2) OVER win
            AS previous_victim_2,

        LAG(legal_ball_flag, 1) OVER win
            AS previous_legal_1,

        LAG(legal_ball_flag, 2) OVER win
            AS previous_legal_2

    FROM bowler_deliveries b

    WINDOW win AS (
        PARTITION BY
            match_id,
            innings_number,
            bowler_id

        ORDER BY
            over_number,
            delivery_in_over
    )
)

SELECT
    m.season,
    m.match_date,
    m.venue,

    s.match_id,
    s.innings_number,
    s.bowler,

    s.previous_ball_2 AS wicket_ball_1,
    s.previous_ball_1 AS wicket_ball_2,
    s.actual_delivery AS wicket_ball_3,

    s.previous_victim_2 AS victim_1,
    s.previous_victim_1 AS victim_2,
    s.victims AS victim_3,

    CASE
        WHEN s.legal_ball_flag = 1
         AND s.previous_legal_1 = 1
         AND s.previous_legal_2 = 1
        THEN 'THREE_LEGAL_BALLS'
        ELSE 'REVIEW_ILLEGAL_DELIVERY'
    END AS candidate_status

FROM sequences s

JOIN staging.stg_matches m
    ON s.match_id = m.match_id

WHERE s.bowler_wickets > 0
  AND s.previous_wicket_1 > 0
  AND s.previous_wicket_2 > 0

ORDER BY
    m.season,
    m.match_date,
    s.match_id,
    s.innings_number,
    s.over_number,
    s.delivery_in_over;




-- Check whether the first-ever BBL hat-trick
-- match exists in our dataset.

SELECT
    match_id,
    season,
    match_date,
    venue,
    team_1,
    team_2
FROM staging.stg_matches
WHERE match_date::DATE = '2012-12-23'
  AND (
      team_1 ILIKE '%Hobart%'
      OR team_2 ILIKE '%Hobart%'
  );

-- =====================================================
-- END
-- =====================================================
