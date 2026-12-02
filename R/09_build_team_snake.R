# DB5 / Sheet 1 — BBL Team Competitive Trajectory (smooth snake-style bump chart)
# Source: your EXISTING bbl_team_season_performance.csv.
# No statistical model: between-season curves are a smooth visual connector only.
# Actual season ranks are preserved in the actual_rank column.
# Requires only base R (no packages).

root <- "C:/Users/yoga/Desktop/Portfolios/BBL"
infile <- file.path(root, "data", "tableau_exports", "bbl_team_season_performance.csv")
outfile <- file.path(root, "data", "tableau_exports", "bbl_team_snake_trajectory.csv")
steps_between_seasons <- 20L

if (!file.exists(infile)) {
  stop(paste0("Input CSV not found:\n", infile,
              "\nUpdate 'infile' at the top of this script to match your existing CSV path."))
}

original <- read.csv(infile, stringsAsFactors = FALSE, check.names = FALSE)
names(original) <- gsub("_+", "_", gsub("[^a-z0-9]+", "_", tolower(trimws(names(original)))))
required <- c("season", "team", "season_rank")
missing_cols <- setdiff(required, names(original))
if (length(missing_cols)) {
  stop(paste("Missing required columns:", paste(missing_cols, collapse = ", "),
             "\nAvailable:", paste(names(original), collapse = ", ")))
}

original$season <- trimws(as.character(original$season))
original$team <- trimws(as.character(original$team))
original$season_rank <- suppressWarnings(as.numeric(original$season_rank))
original$season_year <- suppressWarnings(as.integer(substr(original$season, 1, 4)))
if (anyNA(original$season_year) || anyNA(original$season_rank)) {
  stop("Invalid season or season_rank found. Check your existing team-season CSV.")
}
if (anyDuplicated(original[c("team", "season")])) {
  stop("Duplicate team/season rows detected; one rank per team per season is required.")
}
if (any(original$season_rank < 1 | original$season_rank > 8)) {
  warning("Some season ranks are outside 1–8; check the source data.")
}

# Optional match statistics are present in the existing team-season export.
# These are populated only on REAL season points, never on interpolated points.
optional_col <- function(row, name) {
  if (name %in% names(row)) suppressWarnings(as.numeric(row[[name]])) else NA_real_
}

make_team_curve <- function(d) {
  d <- d[order(d$season_year), , drop = FALSE]
  n <- nrow(d)
  if (n < 2L) stop(paste("Team needs at least 2 seasons:", d$team[1]))
  # July 1 is used to position each season by its starting year.
  anchor_days <- as.numeric(as.Date(paste0(d$season_year, "-07-01")))
  rows <- vector("list", (n - 1L) * steps_between_seasons + 1L)
  k <- 0L

  for (i in seq_len(n - 1L)) {
    for (j in 0:(steps_between_seasons - 1L)) {
      k <- k + 1L
      t <- j / steps_between_seasons
      eased <- 3 * t^2 - 2 * t^3  # smoothstep: no overshoot beyond true ranks
      rank_interp <- d$season_rank[i] +
                     (d$season_rank[i + 1L] - d$season_rank[i]) * eased
      date_interp <- as.POSIXct((anchor_days[i] +
                          (anchor_days[i + 1L] - anchor_days[i]) * t) * 86400,
                          origin = "1970-01-01", tz = "UTC")
      is_actual <- (j == 0L)
      rows[[k]] <- data.frame(
        team = d$team[i],
        season = if (is_actual) d$season[i] else "",
        season_year = if (is_actual) d$season_year[i] else NA_integer_,
        plot_date = format(date_interp, "%Y-%m-%d %H:%M:%S", tz = "UTC"),
        point_order = k,
        smooth_rank = round(rank_interp, 5),
        actual_rank = if (is_actual) d$season_rank[i] else NA_real_,
        win_rate_pct = if (is_actual) optional_col(d[i, , drop = FALSE], "win_rate_pct") else NA_real_,
        matches_played = if (is_actual) optional_col(d[i, , drop = FALSE], "matches_played") else NA_real_,
        wins = if (is_actual) optional_col(d[i, , drop = FALSE], "wins") else NA_real_,
        losses = if (is_actual) optional_col(d[i, , drop = FALSE], "losses") else NA_real_,
        stringsAsFactors = FALSE
      )
    }
  }
  # Include the final genuine season anchor (the last loop excludes t = 1).
  k <- k + 1L
  last <- d[n, , drop = FALSE]
  rows[[k]] <- data.frame(
    team = last$team,
    season = last$season,
    season_year = last$season_year,
    plot_date = paste0(last$season_year, "-07-01 00:00:00"),
    point_order = k,
    smooth_rank = last$season_rank,
    actual_rank = last$season_rank,
    win_rate_pct = optional_col(last, "win_rate_pct"),
    matches_played = optional_col(last, "matches_played"),
    wins = optional_col(last, "wins"),
    losses = optional_col(last, "losses"),
    stringsAsFactors = FALSE
  )
  do.call(rbind, rows)
}

teams <- split(original, original$team)
output <- do.call(rbind, lapply(teams, make_team_curve))
rownames(output) <- NULL
output <- output[order(output$team, output$point_order), ]
write.csv(output, outfile, row.names = FALSE, na = "")

cat("CREATED:", outfile, "\n")
cat("Teams:", length(unique(output$team)), "\n")
cat("True season-ranking anchors:", sum(!is.na(output$actual_rank)), "\n")
cat("Total curve points:", nrow(output), "\n")
cat("Ready for Tableau. The smooth curve is visual only; circle marks show actual season ranks.\n")
