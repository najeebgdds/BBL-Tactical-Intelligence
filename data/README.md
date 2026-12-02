
# BBL Data Sources & Preparation

## Data Source

The original ball-by-ball Big Bash League (BBL) dataset was obtained from [Cricsheet](https://cricsheet.org/).

The project analyses 662 matches across 15 seasons, from 2011/12 to 2025/26.

Cricsheet provides structured cricket match records in JSON format, including match metadata, innings, deliveries, player participation, wickets and other match events.

## Data Extraction & Preparation

The original nested JSON data was explored and processed using Python within Jupyter notebooks.

The workflow included:

1. Exploring match and innings structures.
2. Extracting delivery-level and wicket-level records.
3. Normalising nested JSON into 12 related datasets.
4. Exporting structured CSV files for PostgreSQL.
5. Validating record counts, relationships and data quality.
6. Creating analytical SQL views for Tableau.

## Data Storage

Raw match JSON files are not duplicated in this GitHub repository.

The original source data can be obtained from:

https://cricsheet.org/downloads/

Python extraction and preparation code is available in the repository's `notebooks/` folder.

PostgreSQL table definitions, transformations, analytical views and validation scripts are available in `sql/`.

## Additional Data Enrichment

R was used to enrich player records with batting styles, bowling styles and playing roles.

The player metadata enrichment matched 528 of 534 BBL players (98.9%).

The R scripts are available in the `r/` folder.

## Data Limitations

- Results reflect the available Cricsheet match records.
- Competition formats and rules changed across seasons.
- Some player metadata fields remain incomplete.
- Ties, no-results and Super Overs require separate treatment.
- Smaller venue or player samples can produce less reliable comparisons.

## Data Attribution

Original cricket data: [Cricsheet](https://cricsheet.org/)

This is an independent cricket analytics portfolio project and is not affiliated with Cricket Australia or the Big Bash League.
