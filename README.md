# F1 Analytics — Race Performance & Competitive Intelligence

An end-to-end analytics project examining Formula 1 driver performance, constructor competitiveness, qualifying, circuits, reliability, pit stops and race strategy.

**Analysis period:** 2010–2025  
**Author:** Nav Rai  
**Project status:** Core data engineering and analytical work completed; dashboard and final report are in progress.

## Project at a glance

- Profiled **248,961 source records** across **47 CSV datasets**, examining more than **4.65 million data cells**.
- Validated **12 primary keys**, **21 foreign-key relationships** and **seven analytical business keys**.
- Transformed and loaded **156,167 records** into **12 PostgreSQL tables** through a transactional Python pipeline.
- Built SQL analyses and reusable views, and completed statistical analysis in Python.
- Answered **10 business questions (BQ01–BQ10)** in PostgreSQL, with query executions saved in the repository.

## Repository guide

| Area | Contents |
| --- | --- |
| Data preparation | Source profiling, validation and Python ETL |
| SQL analysis | 10 PostgreSQL business questions, query executions and reusable views |
| Python analysis | Statistical analysis and supporting notebooks |
| Power BI | Dashboard work |

Use the repository folders and filenames to locate each deliverable. Large source datasets are not required to understand the project; the source can be obtained from the F1DB releases linked below.

## Technology

- Python, Pandas, NumPy
- PostgreSQL, psycopg2
- Jupyter Notebook
- Matplotlib, Seaborn
- Power BI
- Git and GitHub

## Selected findings

- Grid-to-finish Pearson correlation ranged from **0.6953 to 0.8264** across the seasons studied.
- Recorded P1 grid entries converted to wins **52.44%** of the time and to podiums **80.49%** of the time.
- Kamui Kobayashi had the highest average net positional gain (**3.18**) among drivers with at least 50 eligible race results.
- Marcus Ericsson improved his starting position in **77.14%** of eligible race results.

These figures describe the analyzed dataset and eligibility rules; they are not causal claims.

## Scope and limitations

The analysis focuses on seasons **2010–2025**, while retaining historical records for broader exploration. Missing historical data and race classifications affect eligibility. Positional gain is not a count of overtakes, and grid conversion rates use recorded grid-position entries rather than independently verified race starts.

## Project status

- [x] Data acquisition, profiling and validation
- [x] Relational model and Python ETL
- [x] PostgreSQL ingestion and reusable analysis views
- [x] Driver, grid-position and constructor analysis
- [x] Teammate and circuit comparisons
- [x] Reliability and pit-stop analysis
- [x] Python statistical analysis
- [x] SQL business questions (BQ01–BQ10) and query executions
- [ ] Interactive Power BI dashboard
- [ ] Final analytical report and reproduction guide

## Data source

Historical data comes from [F1DB](https://github.com/f1db/f1db), licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/). The project transforms the source through column selection, type conversion and naming standardization. Download original CSV files from the [F1DB releases page](https://github.com/f1db/f1db/releases).

## Disclaimer

This is an independent educational and portfolio project. It is not affiliated with Formula 1, the FIA or any constructor.

## Connect

[LinkedIn](https://www.linkedin.com/in/nav-rai-5aba83220/) · [GitHub](https://github.com/Navigos13)
