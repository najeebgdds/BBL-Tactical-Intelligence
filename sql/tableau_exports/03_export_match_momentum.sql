
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 03
-- Source: warehouse.vw_match_momentum
-- Output: bbl_match_momentum.csv
-- Expected rows: 153250
-- Purpose: Match worms, scoring momentum,
--          wickets and turning-point analysis
-- =====================================================

SELECT
    mm.*,

    CASE
        WHEN mm.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN mm.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN mm.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN mm.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN mm.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE mm.venue
    END AS venue_standardised

FROM warehouse.vw_match_momentum mm

ORDER BY
    mm.match_date,
    mm.match_id,
    mm.innings_number,
    mm.over_number,
    mm.delivery_in_over;
