
-- BBL Analytics | 11_stg_match_officials.sql
-- Source: raw.match_officials | Expected: 3232 rows

CREATE OR REPLACE VIEW staging.stg_match_officials AS
SELECT
    o.match_id,

    LOWER(NULLIF(BTRIM(o.official_role), ''))
        AS official_role,

    o.official_position,

    NULLIF(BTRIM(o.official_name), '')
        AS official_name,

    o.official_id

FROM raw.match_officials o;
