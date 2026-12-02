-- =====================================================
-- BBL Analytics: Core Relationship Validation
-- =====================================================

SELECT
    (
        SELECT COUNT(*)
        FROM raw.innings i
        LEFT JOIN raw.matches m
            ON i.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS innings_without_match,

    (
        SELECT COUNT(*)
        FROM raw.deliveries d
        LEFT JOIN raw.matches m
            ON d.match_id = m.match_id
        WHERE m.match_id IS NULL
    ) AS deliveries_without_match,

    (
        SELECT COUNT(*)
        FROM raw.deliveries d
        LEFT JOIN raw.innings i
            ON d.match_id = i.match_id
           AND d.innings_number = i.innings_number
        WHERE i.match_id IS NULL
    ) AS deliveries_without_innings;
