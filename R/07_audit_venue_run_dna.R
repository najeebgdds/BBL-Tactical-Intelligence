
# BBL | DB4 - Venue Run DNA Audit

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

balls <- read.csv(
  "data/tableau_exports/bbl_match_momentum.csv",
  stringsAsFactors = FALSE
)

as_bool <- function(x) {
  tolower(trimws(as.character(x))) %in%
    c("true", "t", "1", "yes")
}

# Exclude Super Overs and illegal deliveries
legal <- balls[
  !as_bool(balls$is_super_over) &
    as_bool(balls$legal_ball_flag),
]

# Create mutually exclusive scoring categories
legal$run_category <- "Other"

legal$run_category[
  legal$total_runs == 0
] <- "Dot"

legal$run_category[
  legal$batter_runs == 1
] <- "Single"

legal$run_category[
  legal$batter_runs == 2
] <- "Double"

legal$run_category[
  legal$batter_runs == 3
] <- "Triple"

legal$run_category[
  as_bool(legal$is_boundary_four)
] <- "Four"

legal$run_category[
  as_bool(legal$is_boundary_six)
] <- "Six"

cat("\n=== DELIVERY AUDIT ===\n")
cat("Total delivery events:", nrow(balls), "\n")
cat("Eligible legal deliveries:", nrow(legal), "\n")

cat("\n=== SCORING CATEGORIES ===\n")
print(table(legal$run_category))

cat("\n=== UNCLASSIFIED LEGAL DELIVERIES ===\n")
print(table(
  legal$batter_runs[legal$run_category == "Other"],
  legal$total_runs[legal$run_category == "Other"]
))

cat("\n=== VENUE COVERAGE ===\n")
cat(
  "Unique venue labels:",
  length(unique(legal$venue_standardised)),
  "\n"
)

cat("\nVENUE RUN DNA AUDIT COMPLETE!\n")
