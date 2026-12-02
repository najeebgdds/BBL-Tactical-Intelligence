
# BBL | DB4 Venue Intelligence - Source Audit

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

folder <- "data/tableau_exports/"

files <- c(
  match = "bbl_match_summary.csv",
  innings = "bbl_innings_summary.csv",
  delivery = "bbl_match_momentum.csv"
)

# Check the three files
for (type in names(files)) {
  path <- file.path(folder, files[[type]])
  
  if (!file.exists(path)) {
    stop(paste("Missing file:", path))
  }
  
  header <- read.csv(path, nrows = 0)
  
  cat("\n==========", toupper(type), "==========\n")
  print(names(header))
}

# Load small summary datasets
matches <- read.csv(
  file.path(folder, files["match"]),
  stringsAsFactors = FALSE
)

innings <- read.csv(
  file.path(folder, files["innings"]),
  stringsAsFactors = FALSE
)

cat("\n========== ROW COUNTS ==========\n")
cat("Matches:", nrow(matches), "\n")
cat("Innings:", nrow(innings), "\n")

# Standardised venue coverage
if ("venue_standardised" %in% names(matches)) {
  
  cat("\n========== VENUE COUNTS ==========\n")
  
  print(sort(
    table(matches$venue_standardised),
    decreasing = TRUE
  ))
  
  cat("\nUnique standardised venues:",
      length(unique(na.omit(
        matches$venue_standardised
      ))), "\n")
}

# Identify fields needed for Venue Intelligence
cat("\n========== MATCH OUTCOME FIELDS ==========\n")

print(grep(
  "winner|result|toss|stage|final|outcome",
  names(matches),
  value = TRUE,
  ignore.case = TRUE
))

cat("\n========== INNINGS SCORE FIELDS ==========\n")

print(grep(
  "runs|wickets|balls|target|super|innings",
  names(innings),
  value = TRUE,
  ignore.case = TRUE
))

cat("\nDB4 SOURCE AUDIT COMPLETE!\n")
