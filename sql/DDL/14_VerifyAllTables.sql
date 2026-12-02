

-- ============================================================
-- BBL Analytics Project
-- VERIFY ALL 12 TABLES
-- ============================================================


-- Verify all raw tables and column counts

SELECT
    table_name,
    COUNT(*) AS total_columns
FROM information_schema.columns
WHERE table_schema = 'raw'
GROUP BY table_name
ORDER BY table_name;
