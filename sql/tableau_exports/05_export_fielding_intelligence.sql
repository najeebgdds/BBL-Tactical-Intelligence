
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 05
-- Source: warehouse.vw_fielding_intelligence
-- Output: bbl_fielding_intelligence.csv
-- Expected rows: 4946
--
-- Purpose:
-- Catches, stumpings, run-out credit,
-- substitute fielding, and venue records.
-- =====================================================

SELECT
    f.*,

    CASE
        WHEN f.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN f.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN f.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN f.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN f.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE f.venue
    END AS venue_standardised

FROM warehouse.vw_fielding_intelligence f

ORDER BY
    f.match_date,
    f.match_id,
    f.innings_number,
    f.fielder_name;
