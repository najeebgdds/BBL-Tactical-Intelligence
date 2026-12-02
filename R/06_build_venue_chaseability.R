
# =====================================================
# BBL | DB4 - Venue Chaseability
# =====================================================

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

matches <- read.csv(
  "data/tableau_exports/bbl_match_summary.csv",
  stringsAsFactors = FALSE
)

# Convert Boolean-like CSV fields consistently
as_bool <- function(x) {
  y <- tolower(trimws(as.character(x)))
  y %in% c("true", "t", "1", "yes")
}

chase <- as_bool(matches$chasing_won_regulation)
defend <- as_bool(matches$batting_first_won_regulation)

no_result <- as_bool(matches$is_no_result)
tie <- as_bool(matches$is_tie)
super_over <- as_bool(matches$has_super_over)
adjusted <- as_bool(matches$has_adjusted_target)

# Exclude ambiguous or adjusted outcomes
valid_result <- (
  xor(chase, defend) &
    !no_result &
    !tie &
    !super_over &
    !adjusted
)

# First-innings scoring sample:
# scheduled 20-over games without adjusted targets
score <- suppressWarnings(
  as.numeric(matches$first_innings_runs)
)

scheduled <- suppressWarnings(
  as.numeric(matches$scheduled_overs)
)

valid_score <- (
  !is.na(score) &
    score > 0 &
    !is.na(scheduled) &
    scheduled >= 20 &
    !adjusted
)

# The scoring sample is a preliminary standard-match
# selection; shortened innings still need a final audit.
matches$score_value <- ifelse(valid_score, score, 0)
matches$score_count <- as.integer(valid_score)

matches$decided_match <- as.integer(valid_result)
matches$chase_win <- as.integer(valid_result & chase)
matches$defend_win <- as.integer(valid_result & defend)

matches$venue_name <- trimws(
  matches$venue_standardised
)

# Group by venue and season
grouped <- split(
  matches,
  interaction(
    matches$venue_name,
    matches$season,
    drop = TRUE
  )
)

result <- do.call(
  rbind,
  lapply(grouped, function(d) {
    data.frame(
      venue_name = d$venue_name[1],
      season = d$season[1],
      matches_played = nrow(d),
      decided_matches = sum(d$decided_match),
      chase_wins = sum(d$chase_win),
      defend_wins = sum(d$defend_win),
      first_innings_runs_sum = sum(d$score_value),
      first_innings_score_count = sum(d$score_count)
    )
  })
)

rownames(result) <- NULL

# Useful checks
cat("Source matches:", nrow(matches), "\n")
cat("Export rows:", nrow(result), "\n")
cat("Total matches retained:",
    sum(result$matches_played), "\n")
cat("Decided matches:",
    sum(result$decided_matches), "\n")
cat("Chase wins:",
    sum(result$chase_wins), "\n")
cat("Defend wins:",
    sum(result$defend_wins), "\n")

stopifnot(
  sum(result$matches_played) == nrow(matches),
  sum(result$chase_wins) +
    sum(result$defend_wins) ==
    sum(result$decided_matches)
)

write.csv(
  result,
  "data/tableau_exports/bbl_venue_chaseability.csv",
  row.names = FALSE
)

cat("VENUE CHASEABILITY EXPORT SAVED!\n")
