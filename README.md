🏏 BBL Tactical Intelligence
15 Seasons of Cricket Data Engineering & Tactical Analytics | 2011/12–2025/26
Python · Jupyter · PostgreSQL · SQL · R · Tableau
Author: Najeeb Ullah  
Source: Cricsheet · Coverage: 662 matches, 15 seasons
![Venue Strategy — Tableau dashboard](assets/dashboard_preview.png)
> An end-to-end analytics project transforming nested ball-by-ball cricket JSON into structured datasets, a PostgreSQL analytical layer, R-enriched player metadata, and seven interactive Tableau dashboards.
Explore: Final analytical report · Tableau workbook · Source notebooks · SQL engineering  
Tableau Public: Direct published workbook URL to be added.
---
Project at a Glance
Metric	Value
Seasons covered	15 (2011/12–2025/26)
Cricsheet match files	662
Normalised data entities	12
Tableau dashboards	7
Player metadata matches	528 / 534 (98.9%)
Analytical Questions
How has T20 scoring evolved? Where do wickets shift match momentum? How do Power Surges, bowling types and innings phases influence scoring? Which venues favour chasing? Which players and teams excel under specific conditions?
Data Engineering Workflow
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
  I --> J[Analytical Report]
```
Acquisition and exploration. Jupyter notebooks inspect nested Cricsheet JSON, match metadata, player lists, innings, deliveries and wicket events, and prepare relational CSV outputs.
PostgreSQL engineering. The `sql/` directory contains DDL, staging transformations, validation queries, warehouse views and Tableau exports. The model separates data grains to avoid double-counting match, innings and delivery information.
R enrichment. R scripts enrich player records with playing roles and batting/bowling styles, and support specialist venue and tactical analyses. Metadata matched 528 of 534 BBL players. This is completed enrichment, not a completed Player of the Match analysis.
Visualisation. Tableau connects analytical datasets through interactive filters, measures, level-of-detail calculations and advanced visualisations.
Seven Interactive Dashboards
Dashboard	Analytical focus
DB1 — BBL Evolution	Match volume by season, innings scoring, bowling economy and toss-outcome flows
DB2 — Match Momentum	Cumulative scoring worm, wickets, actual vs required run rate and chase pressure
DB3 — Batting & Bowling Strategy	Innings phases, Power Surge and pace-versus-spin economy
DB4 — Venue Intelligence	Score spectrum, venue chaseability and scoring-event Run DNA
DB5 — Team Strategy Profiles	Batting risk/reward, pressure performance and team consistency
DB6 — Records & Legends	Batting, bowling and fielding achievements within the dataset
DB7 — Venue Strategy	Venue-specific batting/bowling constellations and player advantage comparisons
The DB7 Venue Advantage analyses compare a player's selected-venue batting strike rate or bowling economy against performance at other venues, with minimum-appearance thresholds. Some venue selections have no eligible players.
Selected Findings
Chasing versus Defending
Across 647 regulation-decided matches, chasing teams won 341 (52.7%), compared with 306 (47.3%) defending wins. Chasing had a modest observed advantage; this does not demonstrate that the toss decision caused the result.
Selected Venue Chase Rates
Venue	Chasing wins	Decided matches	Chase win rate
Manuka Oval	16	24	66.7%
Melbourne Cricket Ground	45	73	61.6%
Adelaide Oval	36	82	43.9%
These comparisons are descriptive; venue sample sizes and differences in playing conditions must be considered.
Selected Individual Records
Within the analysed source records, CA Lynn accumulated 4,088 batting runs and SA Abbott took 185 wickets. These are project-dataset totals, not independently verified official career records.
For detailed methodology, interpretations, figures and limitations, see the full report.
Repository Structure
```text
BBL-Tactical-Intelligence/
├── README.md
├── assets/
│   └── dashboard_preview.png
├── data/
│   └── README.md
├── notebooks/
│   ├── 01_BBL_Data_Exploration.ipynb
│   └── 02_BBL_Prepare_Import_Ready_FINAL.ipynb
├── sql/
│   ├── DDL/
│   ├── Staging/
│   ├── tableau_exports/
│   ├── Validation/
│   └── warehouse/
├── R/
├── tableau/
│   └── BBL.twbx
└── reports/
    └── (final PDF report)
```
Python extraction code lives inside the Jupyter notebooks, not a separate `python/` directory. The SQL and R folders retain the original development structure.
Reproducing the Work
Obtain the BBL JSON records from Cricsheet.
Review and run the two notebooks in `notebooks/` to explore and prepare structured files.
Create the PostgreSQL schema using `sql/DDL/` and load the prepared data.
Run applicable scripts under `sql/Staging/`, `sql/Validation/` and `sql/warehouse/` in dependency order.
Produce relevant Tableau-ready data from `sql/tableau_exports/` and run the R analyses in `R/` as applicable.
Open the packaged Tableau workbook in `tableau/` to explore the final dashboards.
Reproducibility note: The project scripts document the implemented workflow but are not packaged as a one-command automated pipeline. Local paths, database connections and execution settings may require adjustment.
Limitations and Quality Controls
Source coverage reflects available Cricsheet match records, and BBL rules changed over time.
Super Overs, ties and no-results require distinct treatment.
Observed venue and toss associations should not be interpreted as causal effects.
Small player and venue samples can make comparisons unstable; minimum-appearance filters reduce but do not eliminate this issue.
Player metadata enrichment is not complete for every player.
Future Enhancements
Player of the Match intelligence: Extend the completed R player-metadata enrichment into analysis of award frequency, playing roles, bowling vs batting recognition and outstanding performances without POTM awards. The POTM analysis itself remains future work.
Bowling hat-tricks: Identify three consecutive bowler-credited wickets, including sequences spanning overs, while correctly excluding run-outs and other non-bowler dismissals.
Further engineering and analysis: Improve pipeline automation, opposition-adjusted benchmarks and statistical reliability measures.
Sources and Documentation
Cricsheet — ball-by-ball cricket records
Python and Jupyter — data processing and exploration
PostgreSQL — relational database and SQL
R Project and cricketdata — enrichment and analysis
Tableau — analytical dashboards
---
Najeeb Ullah · github.com/najeebgdds  
Report date: 3 December 2026  
Independent portfolio project; not an official Big Bash League publication.
