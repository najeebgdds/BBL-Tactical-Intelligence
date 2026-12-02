
# 🏏 BBL Tactical Intelligence

### 15 Seasons of Cricket Data Engineering & Tactical Analytics | 2011/12–2025/26

**Python · Jupyter · PostgreSQL · SQL · R · Tableau**

**Author:** [Najeeb Ullah](https://github.com/najeebgdds)  
**Dataset:** 662 Big Bash League matches sourced from [Cricsheet](https://cricsheet.org/)

![DB7 — Venue Strategy](assets/dashboard_preview.webp)

> An end-to-end analytics portfolio transforming nested, ball-by-ball cricket JSON into validated relational data, reusable SQL analytics, R-enriched player and venue datasets, and **seven interactive Tableau dashboards**.

**Explore:** [Full Analytical Report (PDF)](reports/BBL_Tactical_Intelligence_Final_Report.pdf) · [Tableau Workbook](tableau/BBL.twbx) · [GitHub Profile](https://github.com/najeebgdds)

**Tableau Public:** Add the direct published-dashboard URL here.

---

## 📊 Project Overview

BBL Tactical Intelligence is an end-to-end data engineering and business intelligence project analysing 15 seasons of Australia's Big Bash League.

The project investigates how cricket matches unfold, how teams approach tactical decisions, and how player and venue performance varies across different conditions.

### Project at a Glance

| Metric | Value |
|---|---:|
| BBL Seasons | 15 |
| Matches Analysed | 662 |
| Extracted Data Entities | 12 |
| Interactive Tableau Dashboards | 7 |
| Tableau Worksheets | 36 |
| R Player Metadata Matches | 528 of 534 (98.9%) |

The analysis covers the 2011/12–2025/26 seasons using the available Cricsheet-derived dataset.

---

## 🎯 Project Objectives

The project aims to answer several important questions:

- How have BBL scoring patterns evolved across 15 seasons?
- How do wickets and scoring rates influence match momentum?
- What tactical differences emerge between opening, middle and death overs?
- How effective is the Power Surge?
- How does pace bowling compare with spin across innings phases?
- Which venues favour chasing or defending?
- How do teams differ in batting aggression and consistency?
- Which players demonstrate significant venue-specific advantages?

---

## 🏗️ Data Engineering Architecture

The project follows a multi-stage analytical workflow.

```mermaid
flowchart TD
    A[Cricsheet BBL JSON] --> B[Python and Jupyter]
    B --> C[12 Related CSV Entities]
    C --> D[PostgreSQL Raw Tables]
    D --> E[SQL Staging and Validation]
    E --> F[Analytical Warehouse Views]
    F --> G[Tableau Data Exports]
    H[R Player and Tactical Enrichment] --> G
    G --> I[Seven Tableau Dashboards]
    I --> J[Analytical Report and GitHub]
```

### 1. Data Acquisition and Exploration

**Tools:** Python, Jupyter Notebook, JSON

The original dataset was obtained from Cricsheet and contains nested JSON records describing matches, innings, deliveries, wickets, players and match events.

Python and Jupyter were used to:

- Explore nested JSON structures.
- Examine match and innings metadata.
- Extract delivery-level information.
- Identify player and match relationships.
- Investigate missing values and unusual records.
- Prepare structured CSV datasets for database import.

### 2. PostgreSQL Data Engineering

**Tools:** PostgreSQL, SQL

The extracted datasets were organised into relational structures and loaded into PostgreSQL.

The engineering workflow included:

- Database and table creation.
- Primary and foreign key relationships.
- Staging transformations.
- Data validation queries.
- Warehouse analytical views.
- Tableau-ready SQL exports.

The database design preserves appropriate data grains to reduce duplication and incorrect aggregation.

### 3. R-Based Data Enrichment

**Tools:** R, cricketdata

R scripts were used for specialised data preparation, including:

- Player metadata enrichment.
- Batting and bowling style information.
- Playing-role enrichment.
- Venue chaseability preparation.
- Venue Run DNA.
- Pace-versus-spin analysis.
- Team ranking trajectories.

Player metadata was successfully matched for **528 of 534 BBL players (98.9%)**.

This enrichment also supports planned Player of the Match intelligence.

---

## 📈 The Seven Tableau Dashboards

### DB1 — BBL Evolution

Explores the league's development across 15 seasons.

**Analyses:**
- Matches by season.
- First- versus second-innings scoring.
- Bowling economy trends.
- Toss decisions and match outcomes.

### DB2 — Match Momentum

Investigates how individual matches develop ball by ball.

**Analyses:**
- Cumulative scoring worm.
- Wicket events.
- Scoring acceleration and slowdowns.
- Actual versus required run rates.
- Chase pressure.

### DB3 — Batting & Bowling Strategy

Examines tactical approaches across innings phases.

**Analyses:**
- Opening, middle and death-over performance.
- Power Surge impact.
- Pace-versus-spin bowling economy.
- Team and season comparisons.

### DB4 — Venue Intelligence

Investigates how grounds influence scoring patterns and match outcomes.

**Analyses:**
- Venue Score Spectrum.
- Venue Chaseability.
- Venue Run DNA.
- Scoring-event distributions.

### DB5 — Team Strategy Profiles

Compares team tactical characteristics.

**Analyses:**
- Batting Risk versus Reward.
- Pressure Specialists.
- Team Dominance and Consistency.
- Tactical differences between teams.

### DB6 — Records & Legends

Explores outstanding individual achievements within the dataset.

**Analyses:**
- Top batting records.
- Top bowling records.
- Fielding intelligence.
- Career performance comparisons.

### DB7 — Venue Strategy

Investigates individual performance advantages at different grounds.

**Analyses:**
- Venue batting constellations.
- Venue bowling constellations.
- Batting strike-rate advantage.
- Bowling economy advantage.

The Venue Advantage calculations compare performance at a selected venue against performance at other venues, with minimum-appearance thresholds.

---

## 🔍 Selected Analytical Findings

### Chasing versus Defending

Across 647 regulation-decided matches:

| Outcome | Wins | Share |
|---|---:|---:|
| Chasing teams | 341 | 52.7% |
| Defending teams | 306 | 47.3% |

Chasing teams recorded a modest overall advantage in the analysed dataset.

This is an observational finding and does not establish that choosing to chase causes victory.

### Venue Chaseability

| Venue | Chase Wins | Decided Matches | Chase Win Rate |
|---|---:|---:|---:|
| Manuka Oval | 16 | 24 | 66.7% |
| Melbourne Cricket Ground | 45 | 73 | 61.6% |
| Adelaide Oval | 36 | 82 | 43.9% |

Venue results vary, and sample sizes must be considered when interpreting differences.

### Individual Records

Within the analysed dataset:

- **CA Lynn:** 4,088 batting runs.
- **SA Abbott:** 185 wickets.

These are totals from the project's source dataset rather than independently verified official all-time records.

### Venue Advantage

Venue-specific batting strike rates and bowling economy rates can differ substantially from a player's performance elsewhere.

The analysis applies minimum-appearance and presentation filters to reduce misleading comparisons from limited observations.

For detailed findings across all seven dashboards, see the [Final Analytical Report](reports/BBL_Tactical_Intelligence_Final_Report.pdf).

---

## 📁 Repository Structure

```text
BBL-Tactical-Intelligence/
│
├── README.md
│
├── assets/
│   └── dashboard_preview.webp
│
├── data/
│   └── README.md
│
├── notebooks/
│   ├── 01_BBL_Data_Exploration.ipynb
│   └── 02_BBL_Prepare_Import_Ready_FINAL.ipynb
│
├── python/
│
├── sql/
│   ├── schema/
│   ├── staging/
│   ├── views/
│   └── validation/
│
├── r/
│
├── tableau/
│   └── BBL.twbx
│
└── reports/
    └── BBL_Tactical_Intelligence_Final_Report.pdf
```

The repository organisation is designed to separate source preparation, engineering, analytical development and published outputs.

---

## ⚙️ Reproducing the Project

1. Download the BBL JSON dataset from [Cricsheet](https://cricsheet.org/).
2. Run the Jupyter exploration and preparation notebooks.
3. Create the PostgreSQL tables using the SQL schema scripts.
4. Import the extracted datasets.
5. Execute staging transformations and validation queries.
6. Build analytical warehouse views and Tableau-ready exports.
7. Run the relevant R enrichment scripts.
8. Open `tableau/BBL.twbx` to explore the dashboards.

Environment-specific paths, dependencies and database settings may require adjustment.

This workflow is not yet packaged as a fully automated one-command pipeline.

---

## ⚠️ Limitations

- Findings depend on the available Cricsheet match records.
- BBL rules and season schedules have changed over time.
- Toss and venue comparisons are observational, not causal.
- Smaller venue samples can produce unstable estimates.
- Super Overs, ties and no-results require separate handling.
- Some player metadata fields may be incomplete.
- Venue Advantage charts may have no qualifying players for certain selections.

---

## 🚀 Future Enhancements

### Player of the Match Intelligence

R-based player metadata enrichment has already been completed.

Future analysis will combine Player of the Match awards with enriched player details to investigate:

- Award frequency by player and playing role.
- Batting versus bowling contributions.
- Differences between performance and award recognition.
- Match-winning performances that did not receive awards.

The player enrichment is complete, but the POTM analysis and dashboard remain future developments.

### Bowling Hat-Trick Analysis

Future work will investigate:

- Three consecutive bowler-credited wickets.
- Hat-tricks spanning consecutive overs.
- Bowling hat-trick records by player and season.
- Validation of dismissal types and unusual innings boundaries.

### Additional Improvements

- Opponent- and venue-adjusted performance comparisons.
- Statistical reliability enhancements.
- Further automation of the end-to-end data pipeline.

---

## 📚 Data Sources and Technology References

- [Cricsheet](https://cricsheet.org/) — Ball-by-ball cricket data.
- [Python](https://www.python.org/) — Data extraction and transformation.
- [Jupyter](https://jupyter.org/) — Data exploration and notebooks.
- [PostgreSQL](https://www.postgresql.org/) — Relational database and analytical SQL.
- [R Project](https://www.r-project.org/) — Statistical computing.
- [cricketdata](https://cran.r-project.org/package=cricketdata) — Cricket player metadata.
- [Tableau](https://www.tableau.com/) — Interactive data visualisation.

---

## 👤 Author

**Najeeb Ullah**

GitHub: [github.com/najeebgdds](https://github.com/najeebgdds)

**Report Date:** 3 December 2026

*This is an independent cricket analytics portfolio project and is not an official Big Bash League publication.*
