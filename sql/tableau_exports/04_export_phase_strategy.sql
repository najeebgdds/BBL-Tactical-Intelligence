
-- =====================================================
-- BBL ANALYTICS | TABLEAU EXPORT 04
-- Source: warehouse.vw_phase_strategy
-- Output: bbl_phase_strategy.csv
-- Purpose: Powerplays, Power Surges,
--          middle/death overs and tactical analysis
-- =====================================================

SELECT
    p.*,

    CASE
        WHEN p.venue IN (
            'Docklands Stadium',
            'Docklands Stadium, Melbourne'
        ) THEN 'Docklands Stadium'

        WHEN p.venue IN (
            'Bellerive Oval',
            'Bellerive Oval, Hobart'
        ) THEN 'Bellerive Oval'

        WHEN p.venue IN (
            'Brisbane Cricket Ground',
            'Brisbane Cricket Ground, Woolloongabba',
            'Brisbane Cricket Ground, Woolloongabba, Brisbane'
        ) THEN 'Brisbane Cricket Ground (Gabba)'

        WHEN p.venue IN (
            'Manuka Oval',
            'Manuka Oval, Canberra'
        ) THEN 'Manuka Oval'

        WHEN p.venue IN (
            'Western Australia Cricket Association Ground',
            'W.A.C.A. Ground'
        ) THEN 'WACA Ground'

        ELSE p.venue
    END AS venue_standardised

FROM warehouse.vw_phase_strategy p

ORDER BY
    p.match_date,
    p.match_id,
    p.innings_number,
    p.analysis_family,
    p.phase_name;
