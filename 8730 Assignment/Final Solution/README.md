# SmartCentres REIT — data pipeline and peer comparison

BSMM.8730 Data Acquisition and Management. An investment-analyst pipeline that collects public market, macroeconomic and issuer data for SmartCentres Real Estate Investment Trust (TSX: SRU.UN), stores cleaned tables in a MySQL-compatible database, and compares the trust with listed peers and the REIT sector.

## Folder structure

```
01_data/
  raw/                                      Collected tabular extracts (CSV/JSON)
  processed/                                Output of 02_notebooks/01_data_cleaning.ipynb
  SOURCES.md                                Provenance for every extract
  collection_issues.md                      Documented gaps (including the 17 unfilled SRU days)
  data_inventory.csv
  smartcentres_pdf_urls.md                  Official PDF URLs (binaries are not bundled)
  SmartCentres_REIT_collected_data.xlsx     Combined workbook of the collected tables
02_notebooks/
  01_data_cleaning.ipynb
  02_load_mysql.ipynb
  03_analysis.ipynb
03_database/
  schema.sql
  analysis_queries.sql
  smartcentres_reit_dump.sql
  db_config.example.env
  start_mariadb.sh
  erd.png / erd.dot
04_outputs/
  figures/                                  Charts from the analysis notebook
  query_results/                            CSV results of the SQL queries
  recommendation.md
code/                                       Collection scripts (code/collect_*.py) and helpers
docs/
README.md
requirements.txt
.gitignore
```

HTML snapshots, extracted PDF text, Valet meta/observation JSON dumps and the SmartCentres PDF binaries themselves were left out of `01_data/raw/` to keep the package compact. Official filings remain available at the URLs in `01_data/smartcentres_pdf_urls.md`.

## Setup

Create a virtual environment and install dependencies:

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

The course brief asked for MySQL or MongoDB. This project uses **MariaDB 11.8.9**, a MySQL-compatible InnoDB server, because the Debian Trixie package list on the build machine did not publish a `mysql-server` candidate. The schema in `03_database/schema.sql` is standard SQL and will also run on MySQL 8.

```bash
sudo apt-get install -y mariadb-server
sudo service mariadb start          # or: bash 03_database/start_mariadb.sh

sudo mariadb <<'SQL'
CREATE DATABASE IF NOT EXISTS smartcentres_reit
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS 'reit_user'@'localhost' IDENTIFIED BY 'SmartCentres8730';
CREATE USER IF NOT EXISTS 'reit_user'@'127.0.0.1' IDENTIFIED BY 'SmartCentres8730';
GRANT ALL PRIVILEGES ON smartcentres_reit.* TO 'reit_user'@'localhost';
GRANT ALL PRIVILEGES ON smartcentres_reit.* TO 'reit_user'@'127.0.0.1';
FLUSH PRIVILEGES;
SQL
```

To restore the already-loaded database without re-running the notebooks:

```bash
mariadb -u reit_user -pSmartCentres8730 -h 127.0.0.1 < 03_database/smartcentres_reit_dump.sql
```

## Run order

Run all commands from the repository root so relative paths resolve.

1. **(Optional) Collect data.** `python code/run_collection.py` then `python code/build_inventory.py`. The collected extracts already in `01_data/raw/` are sufficient to reproduce the rest of the work.
2. **Clean and engineer features.** `jupyter nbconvert --to notebook --inplace --execute 02_notebooks/01_data_cleaning.ipynb`
3. **Load MariaDB / MySQL.** `jupyter nbconvert --to notebook --inplace --execute 02_notebooks/02_load_mysql.ipynb`
4. **Analyse and chart.** `jupyter nbconvert --to notebook --inplace --execute 02_notebooks/03_analysis.ipynb`

The notebooks locate the project root by walking upward until they find `01_data/raw` and `03_database/schema.sql`.

To re-run the analysis queries after the load step:

```bash
mariadb -u reit_user -pSmartCentres8730 -h 127.0.0.1 smartcentres_reit < 03_database/analysis_queries.sql
```

## Database connection

| Setting  | Value              |
|----------|--------------------|
| Host     | `127.0.0.1`        |
| Port     | `3306`             |
| User     | `reit_user`        |
| Password | `SmartCentres8730` |
| Database | `smartcentres_reit`|

Copy `03_database/db_config.example.env` to `03_database/db_config.env` if you need to change these values. The notebooks read that file when it is present, then fall back to the defaults above. `03_database/db_config.env` is gitignored.

Tables: `reit`, `daily_price`, `monthly_metrics`, `dividend`, `macro_daily`, `macro_monthly`, `fundamentals`, `sector_snapshot`. See `03_database/erd.png` for the entity-relationship diagram.

## Data sources

Documented in `01_data/SOURCES.md`. In brief:

- **Yahoo Finance** (via yfinance): daily OHLCV, dividends and splits for SRU-UN.TO, REI-UN.TO, CHP-UN.TO, FCR-UN.TO, CRT-UN.TO, XRE.TO and ^GSPTSE. Retrieved 28 November 2026 (IST).
- **Bank of Canada Valet API**: policy rate, 5-year and 10-year Government of Canada yields, USD/CAD, and monthly CPI. The USD/CAD daily-average series `FXUSDCAD` starts in 2017; 2015–2016 coverage uses the discontinued noon series `IEXE0101`, flagged as a different convention.
- **WOWA.ca Canadian REIT table**: sector snapshot. The page itself is stale (prices and yields as of 23 August 2021). Used only as a cross-check, not as current market data.
- **SmartCentres investor website**: IR-page metrics, the 2026 distribution calendar, and issuer fundamentals (occupancy, FFO, AFFO payout, debt ratios, NAV) read from official PDFs. SEDAR+ was not used for automated web data collection.

Yahoo is missing 17 SmartCentres trading days from 8–30 July 2015. Those days are flagged in `01_data/processed/sru_gap_flags.csv` and are not filled. The primary performance window in the analysis notebook therefore starts at August 2015.


## Packaging

The working copy of this repository is complete in one folder. For upload, the package is split so each archive stays under 25 MB:

- `8730-submission.zip` — notebooks, database files, outputs, collection scripts, documentation and the local git history
- `8730-submission-data.zip` — the `01_data/` folder (raw and processed extracts, `SOURCES.md` and the Excel workbook)

Unzip the data archive into the repository root so that `01_data/` sits beside `02_notebooks/` before running the notebooks.

## GitHub repository

Create a **private** GitHub repository named `8730-assignment`. Add the course account **@amaniati** and all teammates as collaborators, then push this local repository:

```bash
git remote add origin https://github.com/<your-account>/8730-assignment.git
git branch -M main
git push -u origin main
```

The local history already uses feature branches merged into `main`. Do not force-push over teammate work.

The written recommendation is **Hold**. See `02_notebooks/03_analysis.ipynb` and `04_outputs/recommendation.md` for the full write-up and the supporting figures.
