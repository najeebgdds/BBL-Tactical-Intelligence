
# =====================================================
# BBL ANALYTICS | PLAYER METADATA MATCHING
# =====================================================

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

# Locate existing BBL players CSV
paths <- c(
  "data/processed/players.csv",
  "data/import_ready/players.csv"
)

existing <- paths[file.exists(paths)]

if (length(existing) == 0) {
  stop("BBL players.csv not found. Check file path.")
}

# Load both datasets
bbl_players <- read.csv(
  existing[1],
  colClasses = c(player_id = "character")
)

player_meta <- read.csv(
  "data/reference/player_meta.csv",
  colClasses = c(cricsheet_id = "character")
)

# Verify expected columns
stopifnot(
  all(c("player_id", "player_name") %in%
        names(bbl_players)),
  all(c("cricsheet_id", "batting_style",
        "bowling_style", "playing_role") %in%
        names(player_meta))
)

# Match using Cricsheet ID
matched_index <- match(
  trimws(bbl_players$player_id),
  trimws(player_meta$cricsheet_id)
)

# Create enriched player reference
result <- data.frame(
  player_id = bbl_players$player_id,
  player_name = bbl_players$player_name,
  metadata_matched = !is.na(matched_index),
  batting_style = player_meta$batting_style[matched_index],
  bowling_style = player_meta$bowling_style[matched_index],
  playing_role = player_meta$playing_role[matched_index]
)

# Coverage report
has_value <- function(x) {
  !is.na(x) & nzchar(trimws(x))
}

cat("Total BBL players:", nrow(result), "\n")
cat("Players matched:", sum(result$metadata_matched), "\n")
cat("Players unmatched:", sum(!result$metadata_matched), "\n")
cat("Batting styles available:",
    sum(has_value(result$batting_style)), "\n")
cat("Bowling styles available:",
    sum(has_value(result$bowling_style)), "\n")
cat("Playing roles available:",
    sum(has_value(result$playing_role)), "\n")

# Save enriched reference
write.csv(
  result,
  "data/reference/bbl_players_enriched.csv",
  row.names = FALSE,
  na = ""
)

cat("Enriched BBL player reference saved!\n")
