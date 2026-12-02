-- ============================================================
-- 10_create_reviews.sql
-- ============================================================

CREATE TABLE IF NOT EXISTS raw.reviews (
    match_id TEXT,
    innings_number INTEGER,
    over_number INTEGER,
    delivery_in_over INTEGER,
    review_by_team TEXT,
    review_batter TEXT,
    review_batter_id TEXT,
    review_umpire TEXT,
    review_umpire_id TEXT,
    review_decision TEXT,
    review_type TEXT,
    umpires_call BOOLEAN,
    raw_review_json TEXT,

    PRIMARY KEY (
        match_id,
        innings_number,
        over_number,
        delivery_in_over
    )
);

