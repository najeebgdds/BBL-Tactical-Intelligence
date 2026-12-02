
# Check the 6 unmatched BBL players
players <- read.csv(
  "data/reference/bbl_players_enriched.csv",
  colClasses = c(player_id = "character")
)

players[!players$metadata_matched,
        c("player_id", "player_name")]

# Check whether any duplicated metadata IDs
# belong to our BBL players
meta <- read.csv(
  "data/reference/player_meta.csv",
  colClasses = c(cricsheet_id = "character")
)

duplicate_ids <- unique(
  meta$cricsheet_id[duplicated(meta$cricsheet_id)]
)

intersect(duplicate_ids, players$player_id)
