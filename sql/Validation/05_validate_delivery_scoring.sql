-- =====================================================
-- Validate ball-by-ball scoring / Validate Delivery Scoring
-- Lets move into cricket-specific data quality
-- Before calculating batting strike rates, bowling economy, 
-- match momentum or win probabilities, we must verify that the scoring records
-- are internally consistent.
-- =====================================================

SELECT
    COUNT(*) AS total_deliveries,

    -- Total runs should equal batter runs + extras
    COUNT(*) FILTER (
        WHERE total_runs <> batter_runs + extras_runs
    ) AS invalid_run_totals,

    -- Extras should equal their components
    COUNT(*) FILTER (
        WHERE extras_runs <> 
            COALESCE(wides, 0) +
            COALESCE(noballs, 0) +
            COALESCE(byes, 0) +
            COALESCE(legbyes, 0)
    ) AS invalid_extras,

    -- Wides and no-balls are not legal deliveries
    COUNT(*) FILTER (
        WHERE is_legal_delivery IS DISTINCT FROM
            (
                COALESCE(wides, 0) = 0
                AND COALESCE(noballs, 0) = 0
            )
    ) AS invalid_legal_deliveries,

    -- Check for negative scoring values
    COUNT(*) FILTER (
        WHERE batter_runs < 0
           OR extras_runs < 0
           OR total_runs < 0
    ) AS negative_run_records

FROM raw.deliveries;
