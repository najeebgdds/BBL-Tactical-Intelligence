-- =====================================================
-- BBL Analytics: Final Raw Data Import Verification
-- =====================================================

WITH actual AS (
    SELECT 'matches' AS table_name, COUNT(*) AS rows FROM raw.matches
    UNION ALL
    SELECT 'innings', COUNT(*) FROM raw.innings
    UNION ALL
    SELECT 'deliveries', COUNT(*) FROM raw.deliveries
    UNION ALL
    SELECT 'wickets', COUNT(*) FROM raw.wickets
    UNION ALL
    SELECT 'wicket_fielders', COUNT(*) FROM raw.wicket_fielders
    UNION ALL
    SELECT 'powerplays', COUNT(*) FROM raw.powerplays
    UNION ALL
    SELECT 'players', COUNT(*) FROM raw.players
    UNION ALL
    SELECT 'match_players', COUNT(*) FROM raw.match_players
    UNION ALL
    SELECT 'reviews', COUNT(*) FROM raw.reviews
    UNION ALL
    SELECT 'replacements', COUNT(*) FROM raw.replacements
    UNION ALL
    SELECT 'match_officials', COUNT(*) FROM raw.match_officials
    UNION ALL
    SELECT 'match_supersubs', COUNT(*) FROM raw.match_supersubs
),
expected (table_name, expected_rows) AS (
    VALUES
        ('matches', 662),
        ('innings', 1326),
        ('deliveries', 153250),
        ('wickets', 8203),
        ('wicket_fielders', 6161),
        ('powerplays', 1892),
        ('players', 534),
        ('match_players', 14613),
        ('reviews', 205),
        ('replacements', 76),
        ('match_officials', 3232),
        ('match_supersubs', 42)
)
SELECT
    e.table_name,
    e.expected_rows,
    a.rows AS actual_rows,
    CASE
        WHEN a.rows = e.expected_rows THEN 'PASS'
        ELSE 'FAIL'
    END AS status
FROM expected e
LEFT JOIN actual a USING (table_name)
ORDER BY e.table_name;
