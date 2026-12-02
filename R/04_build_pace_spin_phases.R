
# ==========================================================
# BBL ANALYTICS | 04 - PACE VS SPIN PHASES
# ==========================================================

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

# 1. Load existing delivery and player data
balls <- read.csv(
  "data/tableau_exports/bbl_match_momentum.csv",
  colClasses = c(
    match_id = "character",
    bowler_id = "character"
  )
)

players <- read.csv(
  "data/reference/bbl_players_enriched.csv",
  colClasses = c(player_id = "character")
)

stopifnot(!anyDuplicated(players$player_id))

# 2. Standardise bowling style descriptions
style <- tolower(trimws(players$bowling_style))
style[is.na(style)] <- ""
style <- gsub("[-_]", " ", style)
style <- gsub("\\s+", " ", style)

# Recognise spin and pace terminology
is_spin <- grepl(
  "offbreak|legbreak|orthodox|wrist spin|\\bslow\\b",
  style, perl = TRUE
)

is_pace <- grepl(
  "\\bfast\\b|\\bmedium\\b",
  style, perl = TRUE
)

# Do not guess when styles are missing or mixed
players$bowling_type <- ifelse(
  is_spin & !is_pace, "Spin",
  ifelse(
    is_pace & !is_spin,
    "Pace",
    "Unknown / Mixed"
  )
)

# 3. Match delivery bowler IDs to player metadata
idx <- match(
  trimws(balls$bowler_id),
  trimws(players$player_id)
)

balls$bowling_type <- players$bowling_type[idx]
balls$bowling_type[is.na(balls$bowling_type)] <-
  "Unknown / Mixed"

# 4. Exclude Super Overs
super_flag <- tolower(as.character(balls$is_super_over))
balls <- balls[
  !(super_flag %in% c("true", "t", "1")),
]

# 5. Identify over-numbering convention
over_no <- as.numeric(balls$over_number)

if (anyNA(over_no)) {
  stop("Missing or invalid over numbers found.")
}

# Cricsheet often uses zero-based over numbering
if (any(over_no == 0)) {
  over_no <- over_no + 1
} else if (min(over_no) != 1) {
  stop("Unexpected over numbering. Inspect over_number.")
}

# Standard 20-over innings only for phase allocation
keep <- over_no >= 1 & over_no <= 20
balls <- balls[keep, ]
over_no <- over_no[keep]

balls$phase_name <- ifelse(
  over_no <= 6, "Opening (1-6)",
  ifelse(
    over_no <= 16,
    "Middle (7-16)",
    "Death (17-20)"
  )
)

# 6. Validate numerical measures
measure_cols <- c(
  "bowler_runs_conceded",
  "legal_ball_flag",
  "bowler_wickets_on_ball"
)

for (col in measure_cols) {
  balls[[col]] <- as.numeric(balls[[col]])
}

if (anyNA(balls[measure_cols])) {
  stop("Missing numerical measures. Inspect the CSV.")
}

if (!all(balls$legal_ball_flag %in% c(0, 1))) {
  stop("Unexpected legal_ball_flag values.")
}

# 7. Check bowling-style coverage
known <- balls$bowling_type %in% c("Pace", "Spin")

cat("Non-super-over delivery events:", nrow(balls), "\n")
cat("Classified delivery events:", sum(known), "\n")
cat(
  "Delivery classification coverage:",
  round(100 * mean(known), 2), "%\n"
)
cat(
  "Unclassified delivery events:",
  sum(!known), "\n"
)

# 8. Aggregate measures for Tableau
result <- aggregate(
  cbind(
    bowler_runs_conceded,
    legal_ball_flag,
    bowler_wickets_on_ball
  ) ~ season + bowling_team + phase_name + bowling_type,
  data = balls,
  FUN = sum
)

names(result)[names(result) == "legal_ball_flag"] <-
  "legal_balls"

names(result)[names(result) == "bowler_wickets_on_ball"] <-
  "bowler_wickets"

# 9. Add useful inspection measures
result$economy_rate <- ifelse(
  result$legal_balls > 0,
  round(
    6 * result$bowler_runs_conceded /
      result$legal_balls,
    2
  ),
  NA
)

result$wickets_per_100_balls <- ifelse(
  result$legal_balls > 0,
  round(
    100 * result$bowler_wickets /
      result$legal_balls,
    2
  ),
  NA
)

# 10. Export to Tableau
dir.create(
  "data/tableau_exports",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  result,
  "data/tableau_exports/bbl_pace_spin_phases.csv",
  row.names = FALSE,
  na = ""
)

cat("Exported rows:", nrow(result), "\n")
cat("PACE VS SPIN DATASET SAVED!\n")
