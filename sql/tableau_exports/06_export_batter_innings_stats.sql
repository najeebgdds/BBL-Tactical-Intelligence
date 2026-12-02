
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 06
-- Source: warehouse.vw_batter_innings_stats
-- Output: bbl_batter_innings_stats.csv
-- Expected rows: 10531
--
-- Purpose:
-- Individual batting records, milestones,
-- batting averages, strike rates and venue stats.
-- =====================================================

SELECT
    b.*,

    CASE
        WHEN b.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN b.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN b.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN b.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN b.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE b.venue
    END AS venue_standardised

FROM warehouse.vw_batter_innings_stats b

ORDER BY
    b.match_date,
    b.match_id,
    b.innings_number,
    b.batter_name;
