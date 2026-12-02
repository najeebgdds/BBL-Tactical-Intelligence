-- =====================================================
-- Validate player relationships
-- Now let's check that every batter, bowler, non-striker,
-- dismissed player and fielder connects to our raw.players table.
-- This is especially important for the bowling-style enrichment and Best Fielder analysis.
-- =====================================================

SELECT
    (
        SELECT COUNT(*)
        FROM raw.deliveries d
        LEFT JOIN raw.players p
            ON d.batter_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_batters,

    (
        SELECT COUNT(*)
        FROM raw.deliveries d
        LEFT JOIN raw.players p
            ON d.bowler_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_bowlers,

    (
        SELECT COUNT(*)
        FROM raw.deliveries d
        LEFT JOIN raw.players p
            ON d.non_striker_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_non_strikers,

    (
        SELECT COUNT(*)
        FROM raw.wickets w
        LEFT JOIN raw.players p
            ON w.player_out_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_dismissed_players,

    (
        SELECT COUNT(*)
        FROM raw.wicket_fielders f
        LEFT JOIN raw.players p
            ON f.fielder_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_fielders,

    (
        SELECT COUNT(*)
        FROM raw.match_players mp
        LEFT JOIN raw.players p
            ON mp.player_id = p.player_id
        WHERE p.player_id IS NULL
    ) AS invalid_match_players;
