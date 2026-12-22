# F1 Analytics — Race Performance & Competitive Intelligence

An end-to-end Formula 1 analytics project investigating driver performance, constructor competitiveness, qualifying effectiveness, circuit characteristics and race strategy.

## Project Status

**v0.1 — Data foundation and initial SQL analytics completed.**

## Technology Stack

- Python, Pandas and NumPy
- PostgreSQL and psycopg2
- Matplotlib and Seaborn
- Jupyter Notebook
- Git and GitHub
- Power BI (planned)

## Data Engineering

- Profiled 248,961 source records across 47 CSV datasets.
- Examined over 4.65 million data cells for completeness and duplication.
- Validated 12 primary keys, 21 foreign key relationships and seven modern analytical business keys.
- Transformed and ingested 156,167 records into 12 PostgreSQL tables using a transactional bulk-loading pipeline.
- Implemented reusable SQL views for race performance analysis.

## Analytical Scope

Primary analytical period: **2010–2025**.

The historical database is retained to support future analytical expansion.

## Preliminary Findings

- Grid-to-finish Pearson correlation ranged from 0.6953 to 0.8264 across the seasons studied.
- Drivers recorded in P1 converted 52.44% of entries into wins and 80.49% into podium finishes.
- Kamui Kobayashi recorded the highest average net positional gain of 3.18 among drivers with at least 50 eligible race results.
- Marcus Ericsson improved his starting position in 77.14% of his eligible race results.

## Analytical Limitations

- Correlation does not establish causation.
- Positional gains do not represent actual overtake counts.
- Missing historical data and race classifications affect analytical eligibility.
- Grid conversion rates currently use recorded grid-position entries rather than independently verified race starts.

## Project Roadmap

- [x] Data acquisition
- [x] Data profiling and validation
- [x] Relational database modelling
- [x] Python ETL pipeline
- [x] PostgreSQL ingestion
- [x] Initial driver and grid-position analysis
- [x] Constructor performance analysis
- [x] Teammate comparisons
- [x] Circuit analysis
- [x] Reliability and pit-stop analysis
- [x] Python statistical analysis
- [ ] Interactive Power BI dashboard
- [ ] Final analytical report and reproduction guide

## Data Source

Historical Formula 1 data is sourced from [F1DB](https://github.com/f1db/f1db), licensed under [Creative Commons Attribution 4.0 International](https://creativecommons.org/licenses/by/4.0/).

The source data has been transformed through column selection, data type conversion and naming standardization. Original CSV files can be obtained from the [F1DB releases page](https://github.com/f1db/f1db/releases).

## Disclaimer

This is an independent educational and portfolio project and is not affiliated with Formula 1, the FIA or any Formula 1 constructor.

## Author

Nav Rai

[LinkedIn](https://www.linkedin.com/in/nav-rai-5aba83220/) | [GitHub](https://github.com/Navigos13)
