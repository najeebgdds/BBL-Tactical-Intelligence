
-- ============================================================
-- BBL CRICKET ANALYTICS
-- File: 07_validate_wickets_dismissals.sql
-- Database: bbl_analytics_db
-- Schema: raw
-- Source: Cricsheet BBL JSON (2011/12 - 2025/26)
--
-- PURPOSE:
-- 1. Validate wicket event counts against deliveries
-- 2. Investigate multiple-wicket deliveries
-- 3. Classify team and bowler-credited wickets
-- 4. Validate fielder involvement counts
-- 5. Investigate multiple-fielder dismissals
-- 6. Analyse run-out fielder coverage
-- 7. Assess fielding attribution coverage
--
-- READ ONLY: No raw data modifications.
-- ============================================================


-- ============================================================
-- 11F.2: WICKET COUNTS PER DELIVERY
-- ============================================================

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

-- VERIFIED:
-- Deliveries:                 153250
-- Recorded wicket events:       8203
-- Actual wicket records:        8203
-- Mismatches:                      0
-- Multiple-event deliveries:      1
-- NULL wicket counts:             0
-- STATUS: PASS


-- ============================================================
-- 11F.3: INVESTIGATE MULTIPLE-WICKET DELIVERIES
-- ============================================================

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

-- VERIFIED:
-- Match 1386111, innings 2, over 18, delivery 2
-- Event 1: SE Marsh - bowled (DA Payne)
-- Event 2: JM Clarke - retired hurt
--
-- Two recorded events but only one team wicket.
-- Retired hurt must not count as a wicket lost.


-- ============================================================
-- 11F.4: DISMISSAL CLASSIFICATIONS
-- ============================================================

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

-- VERIFIED TOTALS:
-- All recorded events:      8203
-- Team wickets:             8186
-- Bowler-credited wickets:  7637
--
-- CRICKET RULES:
-- Retired hurt: no team or bowler wicket.
-- Retired out: team wicket, no bowler credit.
-- Run out: team wicket, no bowler credit.
-- Obstructing the field: team wicket, no bowler credit.
--
-- Preserve separate derived measures for:
-- 1. Wicket events
-- 2. Team wickets lost
-- 3. Bowler-credited wickets


-- ============================================================
-- 11F.5: FIELDER INVOLVEMENT COUNTS
-- ============================================================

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

-- VERIFIED:
-- Wicket events:              8203
-- Recorded involvements:      6161
-- Actual involvements:        6161
-- Mismatches:                    0
-- Multiple-fielder events:     197
-- NULL counts:                   0
-- STATUS: PASS


-- ============================================================
-- 11F.6: MULTIPLE-FIELDER DISMISSAL TYPES
-- ============================================================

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

-- VERIFIED:
-- Dismissal type: run out
-- Events:                 197
-- Fielder involvements:   406
-- Minimum fielders:         2
-- Maximum fielders:         3
--
-- Derived:
-- Two-fielder run-outs: 185
-- Three-fielder run-outs: 12


-- ============================================================
-- 11F.7: RUN-OUT FIELDER DISTRIBUTION
-- ============================================================

SELECT
    fielder_count,
    COUNT(*) AS run_out_events

FROM raw.wickets
WHERE dismissal_type = 'run out'

GROUP BY fielder_count
ORDER BY fielder_count;

-- VERIFIED:
-- 0 fielders: 171
-- 1 fielder:  177
-- 2 fielders: 185
-- 3 fielders:  12
-- Total:      545
--
-- NOTES:
-- Zero recorded fielders means missing attribution.
-- One recorded fielder does NOT prove a direct hit.
-- Do not assign unrecorded run-outs to individuals.


-- ============================================================
-- 11F.8: FIELDING CONTRIBUTION COVERAGE
-- ============================================================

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

-- VERIFIED:
--
-- CAUGHT
-- Events: 5387
-- No fielder: 0
-- Single-fielder events: 5387
-- Fielder involvements: 5387
--
-- RUN OUT
-- Events: 545
-- No recorded fielder: 171
-- Single-fielder events: 177
-- Multiple-fielder events: 197
-- Fielder involvements: 583
--
-- CAUGHT AND BOWLED
-- Events: 209
-- No separate recorded fielder: 209
-- Potential attribution via bowler_id,
-- subject to further validation.
--
-- STUMPED
-- Events: 191
-- Single-fielder events: 191
-- Fielder involvements: 191


-- ============================================================
-- DATA MODELLING DECISIONS
-- ============================================================

-- 1. Preserve the original wicket and fielder tables.
--
-- 2. Separate wicket events, team wickets and
--    bowler-credited wickets.
--
-- 3. Attribute ordinary catches using wicket_fielders.
--
-- 4. Consider deriving caught-and-bowled catches
--    from bowler_id after validating coverage.
--
-- 5. Preserve run-out participation for each
--    recorded fielder.
--
-- 6. Do not assume single-fielder run-outs are
--    direct hits.
--
-- 7. Do not invent missing fielders for the
--    171 unattributed run-outs.
--
-- 8. Include catches, stumpings and weighted
--    run-out participation in a future Fielding
--    Contribution Index.
--
-- 9. Runs saved and dropped catches are not
--    reliably available from the current dataset.
--
-- ============================================================
-- END OF FILE: 07_validate_wickets_dismissals.sql
-- ============================================================
