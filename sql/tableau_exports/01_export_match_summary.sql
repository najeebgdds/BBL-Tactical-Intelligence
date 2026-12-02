
-- BBL Analytics | Tableau Export 01
-- Source: warehouse.vw_match_summary
-- Output: data/tableau_exports/bbl_match_summary.csv
-- Expected rows: 662
-- Purpose: Venue intelligence, toss analysis,
--          chasing/defending and match records.

SELECT
    m.*,

    CASE
        WHEN m.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN m.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN m.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN m.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN m.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE m.venue
    END AS venue_standardised

FROM warehouse.vw_match_summary m

ORDER BY
    m.match_date,
    m.match_id;
