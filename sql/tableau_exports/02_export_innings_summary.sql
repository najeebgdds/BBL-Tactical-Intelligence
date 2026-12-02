
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 02
-- Source: warehouse.vw_innings_summary
-- Output: bbl_innings_summary.csv
-- Expected rows: 1326
-- =====================================================

SELECT
    i.*,

    CASE
        WHEN i.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN i.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN i.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN i.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN i.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE i.venue
    END AS venue_standardised

FROM warehouse.vw_innings_summary i

ORDER BY
    i.match_date,
    i.match_id,
    i.innings_number;
