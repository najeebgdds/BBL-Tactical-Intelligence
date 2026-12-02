-- ============================================================
-- BBL Analytics Project
-- Schema Creation
-- ============================================================

CREATE SCHEMA IF NOT EXISTS raw;

CREATE SCHEMA IF NOT EXISTS staging;

CREATE SCHEMA IF NOT EXISTS warehouse;


-- LETS VERIFY THE ABOVE CEATED SCHEMAS

SELECT SCHEMA_NAME
FROM INFORMATION_SCHEMA.SCHEMATA
WHERE SCHEMA_NAME IN ('raw','staging','warehouse')
ORDER BY schema_name;