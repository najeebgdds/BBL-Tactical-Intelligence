
# 🏏 BBL Tactical Intelligence

### 15 Seasons of Cricket Data Engineering & Tactical Analytics | 2011/12–2025/26

**Python · Jupyter · PostgreSQL · SQL · R · Tableau**

**Author:** [Najeeb Ullah](https://github.com/najeebgdds)  
**Source:** [Cricsheet](https://cricsheet.org/)  
**Coverage:** 662 matches across 15 seasons

![Venue Strategy — Tableau Dashboard](assets/dashboard_preview.png)

> An end-to-end analytics project transforming nested ball-by-ball cricket JSON into structured datasets, a PostgreSQL analytical layer, R-enriched player metadata, and seven interactive Tableau dashboards.

## 🔗 Explore the Project

| Platform | Project Link |
|---|---|
| 📊 Tableau Public | [Explore Seven Interactive Dashboards](https://public.tableau.com/app/profile/najeeb.ullah1185/viz/BBL_17962250464740/DB7VenueStrategy) |
| 📓 Kaggle | [BBL Tactical Intelligence — 15 Seasons of Cricket](https://www.kaggle.com/code/najeebgdds/bbl-tactical-intelligence-15-seasons-of-cricket) |
| 💻 GitHub | [Source Code & Data Engineering](https://github.com/najeebgdds/BBL-Tactical-Intelligence) |
| 📄 Final Report | [Technical & Analytical Report](reports/) |
| 📈 Tableau Workbook | [Download BBL.twbx](tableau/BBL.twbx) |

---

## 📌 Project at a Glance

| Metric | Value |
|---|---:|
| Seasons covered | 15 (2011/12–2025/26) |
| Cricsheet match files | 662 |
| Normalised data entities | 12 |
| Recorded deliveries | 153,250 |
| Wickets | 8,203 |
| Unique players | 534 |
| Tableau dashboards | 7 |
| R player metadata matches | 528 / 534 (98.9%) |

---

## 🎯 Analytical Questions

This project investigates:

- How has T20 scoring evolved across 15 BBL seasons?
- Where do wickets shift match momentum?
- How do Power Surges and innings phases influence scoring?
- How does pace bowling compare with spin?
- Which venues favour chasing or defending?
- Which teams demonstrate strong tactical consistency?
- Which batters and bowlers perform particularly well at specific venues?

---

## 🏗️ Data Engineering Workflow

```mermaid
flowchart TD
    A[Cricsheet BBL JSON] --> B[Python in Jupyter]
    B --> C[12 Normalised Data Entities]
    C --> D[PostgreSQL Tables]
    D --> E[Staging and Validation SQL]
    E --> F[Warehouse Analytical Views]
    F --> G[Tableau-ready Exports]
    H[R Enrichment and Tactical Analysis] --> G
    G --> I[Seven Tableau Dashboards]
    I --> J[Analytical Report and Portfolio]
```

### 1. Data Acquisition & Exploration

Python and Jupyter notebooks were used to examine the nested Cricsheet JSON records.

The exploration covered match metadata, player lists, innings, deliveries, wickets, powerplays and other match events.

The data was prepared into 12 related datasets for relational modelling.

**Explore the notebook on Kaggle:**

[BBL Tactical Intelligence — Data Exploration & Engineering](https://www.kaggle.com/code/najeebgdds/bbl-tactical-intelligence-15-seasons-of-cricket)

### 2. PostgreSQL Data Engineering

The `sql/` directory contains:

- DDL scripts for database tables and relationships.
- Staging transformations.
- Validation and data-quality queries.
- Warehouse analytical views.
- Tableau-ready data exports.

The data model separates match, innings, delivery and dismissal grains to reduce incorrect aggregation and double-counting.

### 3. R Data Enrichment

R scripts enriched player records with additional metadata, including playing roles and batting/bowling styles.

**528 of 534 BBL players (98.9%)** were matched with external metadata using R.

Additional R work supported tactical and venue analyses.

The player enrichment is complete, while Player of the Match analysis remains a future enhancement.

### 4. Tableau Visualisation

Tableau was used to develop seven interactive analytical dashboards.

The work includes advanced visualisations, interactive filtering, calculated metrics, level-of-detail expressions and venue-specific performance comparisons.

[Explore the Published Tableau Dashboards](https://public.tableau.com/app/profile/najeeb.ullah1185/viz/BBL_17962250464740/DB7VenueStrategy)

---

## 📊 Seven Interactive Dashboards

| Dashboard | Analytical Focus |
|---|---|
| **DB1 — BBL Evolution** | Match volume, scoring trends, economy and toss-outcome flows |
| **DB2 — Match Momentum** | Scoring worm, wickets, run rates and chase pressure |
| **DB3 — Batting & Bowling Strategy** | Innings phases, Power Surge and pace-versus-spin economy |
| **DB4 — Venue Intelligence** | Venue Score Spectrum, chaseability and Run DNA |
| **DB5 — Team Strategy Profiles** | Batting risk/reward, pressure performance and consistency |
| **DB6 — Records & Legends** | Batting, bowling and fielding records |
| **DB7 — Venue Strategy** | Venue constellations and batting/bowling advantages |

### Venue Advantage Analysis

DB7 compares each player's selected-venue performance against their performance at other grounds.

- **Batting Advantage:** Difference in batting strike rate.
- **Bowling Advantage:** Improvement in bowling economy.
- **Minimum appearances:** Applied to reduce unreliable small-sample comparisons.

Some venue selections may have no qualifying players.

---

## 🔍 Selected Analytical Findings

### 1. Chasing versus Defending

Across 647 regulation-decided matches:

| Result | Wins | Percentage |
|---|---:|---:|
| Chasing teams | 341 | 52.7% |
| Defending teams | 306 | 47.3% |

Chasing teams recorded a modest observed advantage.

This descriptive relationship does not establish that winning the toss or choosing to chase causes victory.

### 2. Venue Chaseability

| Venue | Chasing Wins | Decided Matches | Chase Win Rate |
|---|---:|---:|---:|
| Manuka Oval | 16 | 24 | 66.7% |
| Melbourne Cricket Ground | 45 | 73 | 61.6% |
| Adelaide Oval | 36 | 82 | 43.9% |

Venue outcomes vary substantially, although differences in sample sizes and playing conditions must be considered.

### 3. Individual Records

Within the analysed Cricsheet dataset:

- **CA Lynn:** 4,088 batting runs.
- **SA Abbott:** 185 wickets.

These are project-dataset totals rather than independently verified official career records.

### 4. Venue-Specific Performance

The Venue Strategy dashboard identifies differences between player performance at individual grounds and performance elsewhere.

Batting strike-rate and bowling-economy comparisons demonstrate how individual performance can vary by venue.

For detailed analysis, charts, methodology and limitations, see the [Final Analytical Report](reports/).

---

## 📁 Repository Structure

```text
BBL-Tactical-Intelligence/
│
├── README.md
│
├── assets/
│   └── dashboard_preview.png
│
├── data/
│   └── README.md
│
├── notebooks/
│   ├── 01_BBL_Data_Exploration.ipynb
│   └── 02_BBL_Prepare_Import_Ready_FINAL.ipynb
│
├── sql/
│   ├── DDL/
│   ├── Staging/
│   ├── tableau_exports/
│   ├── Validation/
│   └── warehouse/
│
├── R/
│
├── tableau/
│   └── BBL.twbx
│
└── reports/
    └── Final BBL Analytical Report (PDF)
```

Python extraction code is contained within the Jupyter notebooks rather than a separate `python/` directory.

The SQL and R folders retain their original development structures.

---

## ⚙️ Reproducing the Work

1. Obtain the BBL JSON match records from [Cricsheet](https://cricsheet.org/).
2. Explore the dataset using the notebooks in `notebooks/`.
3. Create the PostgreSQL database using scripts in `sql/DDL/`.
4. Load the extracted datasets.
5. Run transformations and validation queries in the appropriate SQL folders.
6. Execute warehouse views and generate Tableau-ready exports.
7. Run applicable R enrichment and tactical analysis scripts.
8. Open `tableau/BBL.twbx` to explore the completed dashboards.

### Reproducibility Note

The project documents the implemented analytical workflow but is not packaged as a fully automated one-command pipeline.

Local paths, database connection settings and execution dependencies may require adjustment.

The [Kaggle Notebook](https://www.kaggle.com/code/najeebgdds/bbl-tactical-intelligence-15-seasons-of-cricket) provides an accessible demonstration of the JSON exploration and relational extraction stages.

---

## ⚠️ Limitations & Quality Controls

- Source coverage reflects available Cricsheet match records.
- Competition formats and rules changed across BBL seasons.
- Super Overs, ties and no-results require separate treatment.
- Toss and venue associations should not be interpreted as causal effects.
- Small player and venue samples may produce unstable estimates.
- Minimum-appearance filters reduce, but do not eliminate, sampling limitations.
- Some external player metadata remains incomplete.

---

## 🚀 Future Enhancements

### Player of the Match Intelligence

The R-based player metadata enrichment has already been completed.

Future analysis will combine POTM awards with enriched player details to investigate:

- Player of the Match frequency by player.
- Awards by batting/bowling style and playing role.
- Batting versus bowling recognition.
- Strong performances that did not receive POTM awards.

**Status:** Player metadata enrichment completed; POTM analysis remains future work.

### Bowling Hat-Trick Intelligence

Future analysis will investigate:

- Three consecutive bowler-credited wickets.
- Hat-tricks spanning consecutive overs.
- Hat-trick records by player and season.
- Accurate exclusion of run-outs and other non-bowler dismissals.

### Further Engineering & Analytics

- Greater pipeline automation.
- Opposition-adjusted performance benchmarks.
- Additional statistical reliability measures.
- Further tactical intelligence and interactive analysis.

---

## 📚 Sources & Documentation

- [Cricsheet](https://cricsheet.org/) — Ball-by-ball cricket records.
- [Python](https://www.python.org/) — Data processing.
- [Jupyter](https://jupyter.org/) — Exploration notebooks.
- [PostgreSQL](https://www.postgresql.org/) — Relational database and analytical SQL.
- [R Project](https://www.r-project.org/) — Statistical computing.
- [cricketdata](https://cran.r-project.org/package=cricketdata) — Player metadata enrichment.
- [Tableau](https://www.tableau.com/) — Interactive dashboards.

---

## 👤 Author

**Najeeb Ullah**

**GitHub:** [github.com/najeebgdds](https://github.com/najeebgdds)

**Kaggle:** [BBL Tactical Intelligence Notebook](https://www.kaggle.com/code/najeebgdds/bbl-tactical-intelligence-15-seasons-of-cricket)

**Tableau Public:** [BBL Venue Strategy & Interactive Dashboards](https://public.tableau.com/app/profile/najeeb.ullah1185/viz/BBL_17962250464740/DB7VenueStrategy)

**Report Date:** 3 December 2026

*This is an independent cricket analytics portfolio project and is not an official Big Bash League publication.*
