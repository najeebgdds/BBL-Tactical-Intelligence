
# ===================================================
# BBL | DB4 - Venue Run DNA
# ===================================================

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

balls <- read.csv(
  "data/tableau_exports/bbl_match_momentum.csv",
  colClasses = c(match_id = "character"),
  stringsAsFactors = FALSE
)

as_bool <- function(x) {
  tolower(trimws(as.character(x))) %in%
    c("true", "t", "1", "yes")
}

# 1. Keep regular legal deliveries
legal <- balls[
  !as_bool(balls$is_super_over) &
    as_bool(balls$legal_ball_flag),
]

stopifnot(nrow(legal) == 148218)

# 2. Classify scoring outcomes
legal$run_category <- "Other"

legal$run_category[
  which(legal$total_runs == 0)
] <- "Dot"

legal$run_category[
  which(legal$batter_runs == 1)
] <- "Single"

legal$run_category[
  which(legal$batter_runs == 2)
] <- "Double"

legal$run_category[
  which(legal$batter_runs == 3)
] <- "Triple"

legal$run_category[
  which(as_bool(legal$is_boundary_four))
] <- "Four"

legal$run_category[
  which(as_bool(legal$is_boundary_six))
] <- "Six"

categories <- c(
  "Dot", "Single", "Double",
  "Triple", "Four", "Six", "Other"
)

print(table(legal$run_category))

# 3. Validate important grouping fields
if (anyNA(legal[, c(
  "match_id", "season", "venue_standardised"
)])) {
  stop("Missing match, season or venue identifiers.")
}

# 4. Create individual-season and all-season records
yearly <- data.frame(
  match_id = legal$match_id,
  season = legal$season,
  venue_name = legal$venue_standardised,
  run_category = legal$run_category
)

overall <- yearly
overall$season <- "All Seasons"

d <- rbind(yearly, overall)

# 5. Count deliveries by venue, season and outcome
counts <- aggregate(
  list(venue_balls = rep.int(1L, nrow(d))),
  by = list(
    season = d$season,
    venue_name = d$venue_name,
    run_category = d$run_category
  ),
  FUN = sum
)

# Ensure every venue has all seven categories,
# including categories with zero deliveries
pairs <- unique(counts[c("season", "venue_name")])

grid <- merge(
  pairs,
  data.frame(run_category = categories),
  by = NULL
)

counts <- merge(
  grid, counts,
  by = c("season", "venue_name", "run_category"),
  all.x = TRUE
)

counts$venue_balls[is.na(counts$venue_balls)] <- 0

# 6. Total legal balls at each venue
venue_totals <- aggregate(
  list(venue_legal_balls = counts$venue_balls),
  by = counts[c("season", "venue_name")],
  FUN = sum
)

# 7. BBL-wide frequency for each outcome
league <- aggregate(
  list(league_balls = counts$venue_balls),
  by = counts[c("season", "run_category")],
  FUN = sum
)

league_totals <- aggregate(
  list(league_legal_balls = league$league_balls),
  by = list(season = league$season),
  FUN = sum
)

# 8. Distinct matches at each venue
unique_matches <- unique(
  d[c("season", "venue_name", "match_id")]
)

match_counts <- aggregate(
  list(matches_played = rep.int(
    1L, nrow(unique_matches)
  )),
  by = unique_matches[c("season", "venue_name")],
  FUN = sum
)

# 9. Combine venue and league measures
result <- merge(
  counts, venue_totals,
  by = c("season", "venue_name")
)

result <- merge(
  result, league,
  by = c("season", "run_category")
)

result <- merge(
  result, league_totals,
  by = "season"
)

result <- merge(
  result, match_counts,
  by = c("season", "venue_name")
)

# 10. Calculate actual frequencies and deviation
venue_rate <- result$venue_balls /
  result$venue_legal_balls

league_rate <- result$league_balls /
  result$league_legal_balls

result$venue_pct <- round(
  100 * venue_rate, 2
)

result$league_pct <- round(
  100 * league_rate, 2
)

result$deviation_pp <- round(
  100 * (venue_rate - league_rate), 2
)

# Validate totals before hiding Other
stopifnot(
  sum(counts$venue_balls[
    counts$season == "All Seasons"
  ]) == 148218
)

# 11. Display six main scoring categories
result <- result[
  result$run_category != "Other",
]

result$category_order <- match(
  result$run_category,
  categories
)

result <- result[
  order(
    result$season,
    result$venue_name,
    result$category_order
  ),
]

# 12. Export
output <- "data/tableau_exports/bbl_venue_run_dna.csv"

write.csv(
  result,
  output,
  row.names = FALSE
)

cat("\nVENUE RUN DNA EXPORT SUMMARY\n")
cat("Eligible legal balls: 148218\n")
cat("Venue labels:",
    length(unique(result$venue_name)), "\n")
cat("Exported rows:", nrow(result), "\n")
cat("Saved to:", output, "\n")
cat("VENUE RUN DNA EXPORT COMPLETE!\n")
