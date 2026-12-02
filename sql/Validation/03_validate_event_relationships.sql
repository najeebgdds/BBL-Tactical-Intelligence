
-- =====================================================
-- BBL Analytics: Event Relationship Validation
-- For our Best Fielder and Power Surge analyses.
-- =====================================================

SELECT
    -- Wickets must reference valid deliveries
    (
        SELECT COUNT(*)
        FROM raw.wickets w
        LEFT JOIN raw.deliveries d
            ON w.match_id = d.match_id
           AND w.innings_number = d.innings_number
           AND w.over_number = d.over_number
           AND w.delivery_in_over = d.delivery_in_over
        WHERE d.match_id IS NULL
    ) AS wickets_without_delivery,

    -- Fielders must reference valid wicket events
    (
        SELECT COUNT(*)
        FROM raw.wicket_fielders f
        LEFT JOIN raw.wickets w
            ON f.wicket_id = w.wicket_id
        WHERE w.wicket_id IS NULL
    ) AS fielders_without_wicket,

    -- Powerplays must reference valid innings
    (
        SELECT COUNT(*)
        FROM raw.powerplays p
        LEFT JOIN raw.innings i
            ON p.match_id = i.match_id
           AND p.innings_number = i.innings_number
        WHERE i.match_id IS NULL
    ) AS powerplays_without_innings;
