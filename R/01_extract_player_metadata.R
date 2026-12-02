
# BBL Cricket Analytics
# Set working directory

setwd("C:/Users/yoga/Desktop/Portfolios/BBL")

# Verify location
getwd()

# Create folders for R scripts and reference data
dir.create("R", showWarnings = FALSE)
dir.create("data/reference",
           recursive = TRUE,
           showWarnings = FALSE)


# =====================================================
# BBL ANALYTICS | PLAYER METADATA EXTRACTION
# Source: cricketdata R package
# =====================================================

# 1. Install package if needed
if (!requireNamespace("cricketdata", quietly = TRUE)) {
  install.packages("cricketdata")
}

# 2. Load player metadata
library(cricketdata)
data("player_meta", package = "cricketdata")

# 3. Inspect the dataset
cat("Total players:", nrow(player_meta), "\n")
cat("Total columns:", ncol(player_meta), "\n")

print(names(player_meta))

# 4. Create reference folder
dir.create(
  "data/reference",
  recursive = TRUE,
  showWarnings = FALSE
)

# 5. Export to CSV
write.csv(
  player_meta,
  "data/reference/player_meta.csv",
  row.names = FALSE,
  na = ""
)

cat("Player metadata successfully exported!\n")

