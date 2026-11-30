# Data sources

Compiled: 2026-11-28 02:24:51 IST (Asia/Calcutta, IST).
This file describes every raw file produced in the data-acquisition step of the BSMM.8730 pipeline.
License and terms belong to the original publishers; the files here are retained for coursework and analysis.

## 1. Yahoo Finance via yfinance

- Library: [yfinance](https://pypi.org/project/yfinance/)
- Underlying source: Yahoo Finance quote and fundamentals APIs
- Retrieval: 28 November 2026 (IST). See each file's `retrieved_at_ist` field where present.
- Tickers: SRU-UN.TO (SmartCentres), REI-UN.TO (RioCan), CHP-UN.TO (Choice Properties),
  FCR-UN.TO (First Capital), CRT-UN.TO (CT REIT), XRE.TO (iShares S&P/TSX Capped REIT ETF),
  ^GSPTSE (S&P/TSX Composite Index).
- Fields (daily OHLCV): date, open, high, low, close, adj close, volume, dividends, stock_splits.
- Also collected: dividend series, split series, `.info` snapshot, annual and quarterly income statement,
  balance sheet and cash-flow line items where Yahoo exposes them.
- Notes:
  - Yahoo unit-trust tickers use a hyphen (`SRU-UN.TO`), not the TSX-style dot (`SRU.UN`).
  - `history(period='max')` was requested so the file keeps the longest available Yahoo history.
    A convenience slice `all_ohlcv_daily_from_2015.csv` starts at 2015-01-01.
  - In yfinance 1.8, `dividendYield` may already be a percent (for example 6.57) while
    `trailingAnnualDividendYield` is a fraction (0.0657). Use the raw fields carefully.
  - Yahoo financial statements for Canadian REITs can be incomplete or delayed; issuer filings are authoritative.
  - Yahoo terms: https://legal.yahoo.com/us/en/yahoo/terms/otos/index.html

- `SRU-UN.TO`: 5793 daily rows, 2003-10-09 to 2026-11-27 (covers 2015+ : True).
- `REI-UN.TO`: 7767 daily rows, 1996-04-25 to 2026-11-27 (covers 2015+ : True).
- `CHP-UN.TO`: 3363 daily rows, 2013-07-05 to 2026-11-27 (covers 2015+ : True).
- `FCR-UN.TO`: 6111 daily rows, 2002-07-30 to 2026-11-27 (covers 2015+ : True).
- `CRT-UN.TO`: 3285 daily rows, 2013-10-24 to 2026-11-27 (covers 2015+ : True).
- `XRE.TO`: 6054 daily rows, 2002-10-22 to 2026-11-27 (covers 2015+ : True).
- `^GSPTSE`: 11906 daily rows, 1979-06-29 to 2026-11-27 (covers 2015+ : True).

## 2. Bank of Canada Valet API

- API: https://www.bankofcanada.ca/valet
- Documentation: https://www.bankofcanada.ca/valet-api-how-to/
- Terms: https://www.bankofcanada.ca/terms/
- Requested window: 2015-01-01 to 2026-11-28
- Retrieved: 2026-11-28 02:24:35 IST IST
- Daily series:
  - `V39079` — target for the overnight rate (policy rate), percent, business daily
  - `BD.CDN.5YR.DQ.YLD` — Government of Canada 5-year benchmark bond yield, percent
  - `BD.CDN.10YR.DQ.YLD` — Government of Canada 10-year benchmark bond yield, percent
  - `FXUSDCAD` — USD/CAD daily average exchange rate (CAD per USD)
- Monthly series:
  - `V41690973` — Total CPI, index 2002=100
  - `STATIC_TOTALCPICHANGE` — Total CPI, year-over-year percent change (unadjusted)
- Files: tidy wide and long CSVs and the combined FX series (`boc_fx_combined.csv`, `boc_fx_iexe0101_noon.csv`). Official Valet meta/observation JSON dumps are not bundled.
- Notes: business-daily series have no weekend or holiday observations; that is expected, not a collection error.
- `FXUSDCAD` in Valet begins on 2017-01-03 (daily average). The discontinued noon series `IEXE0101`
  covers 2015-01-02 to 2017-04-28 and is saved in `boc_fx_iexe0101_noon.csv`. `boc_fx_combined.csv`
  uses FXUSDCAD when present and IEXE0101 only when FXUSDCAD is missing. Noon and daily-average
  rates are not methodologically identical.

- `V39079`: 3092 non-null of 3094 observations, 2015-01-01 to 2026-11-26 (missing cells in the calendar of returned dates: 2).
- `BD.CDN.5YR.DQ.YLD`: 2970 non-null of 3094 observations, 2015-01-01 to 2026-11-26 (missing cells in the calendar of returned dates: 124).
- `BD.CDN.10YR.DQ.YLD`: 2970 non-null of 3094 observations, 2015-01-01 to 2026-11-26 (missing cells in the calendar of returned dates: 124).
- `FXUSDCAD`: 2470 non-null of 3094 observations, 2015-01-01 to 2026-11-26 (missing cells in the calendar of returned dates: 624).
- `V41690973`: 142 non-null of 142 observations, 2015-01-01 to 2026-10-01 (missing cells in the calendar of returned dates: 0).
- `STATIC_TOTALCPICHANGE`: 142 non-null of 142 observations, 2015-01-01 to 2026-10-01 (missing cells in the calendar of returned dates: 0).

## 3. WOWA.ca Canadian REIT table

- URL: https://wowa.ca/reit-canada
- Retrieved: 2026-11-28 02:21:24 IST IST
- Page title: Real Estate Investment Trust (REIT) in Canada | WOWA.ca
- Tables found: 4
- Warning: The WOWA page historically carries a last-updated date in 2021-2022. Treat yields and prices as a sector snapshot with a stale as-of date, not as current market data. Cross-check against yfinance.
- Staleness snippets captured from the page:
  - "REIT) in Canada This Page's Content Was Last Updated: August 2, 2022 WOWA ® Simply Know Your Options What You Should Know REITs allow you to invest in real estate without needing to manage a property."
  - "REIT) in Canada This Page's Content Was Last Updated: August 2, 2022 WOWA ® Simply Know Your Options What You Should Know REITs allow you to invest in real estate without needing to manage a property."
  - 'tion, dividend yield, and 5-year return as of August 23, 2021. REIT Symbol (TSX) Type Share Price Market Cap Yield Canadian Apartment Properties REIT (CAPREIT) CAR.UN Residential Apartments $60.70 $10'
  - 'tion, dividend yield, and 5-year return as of August 23, 2021. REIT Symbol (TSX) Type Share Price Market Cap Yield Canadian Apartment Properties REIT (CAPREIT) CAR.UN Residential Apartments $60.70 $10'
  - "a This Page's Content Was Last Updated: August 2, 2022 WOWA ® Simply Know Your Options What You Should Know REITs allow you to invest in real estate without needing to manage a property. Investors rec"
- License / terms: see the WOWA website; data is used here for academic comparison only.

## 4. SmartCentres official website

- Home: https://smartcentres.com/
- Investors: https://smartcentres.com/investors/
- Retrieved: 2026-11-28 02:21:05 IST IST
- HTML snapshots of the home and investors pages were collected for parsing; they are not bundled in this submission.
- IR-page metrics and the 2026 distribution table were parsed from the live investors page.
- Key PDFs (annual report, Q3 2026 press release, MD&A, financial statements, investor presentation,
  Q2 2026 MD&A, year-end 2025 press release, November 2026 distribution, 2025 AIF) were downloaded
  from smartcentres.com and text-extracted for later fundamental tabulation.
- SEDAR+ was not used for automated web data collection. The filings portal typically requires a browser session and blocks automated access.
  Issuer PDFs on smartcentres.com are the same documents filed on SEDAR+.
- Curated issuer fundamentals (occupancy, FFO, AFFO payout, debt/assets, NAV, property count)
  are in `01_data/raw/smartcentres/fundamentals_official.csv`. Every row cites a source URL,
  document date and location in the filing. Values were read from the downloaded PDFs / IR page;
  none were estimated.
- Copyright remains with SmartCentres REIT; files are retained for coursework.

Downloaded documents:
- 2025 Annual Report (includes year-end MD&A): `2025-SmartCentres-REIT-Annual-Report.pdf` — https://smartcentres.com/wp-content/uploads/2026/04/2025-SmartCentres-REIT-Annual-Report.pdf — status=downloaded, bytes=5825784, pages=142
- Q3 2026 press release: `2026-11-04-Q3-2026-Press-Release.pdf` — https://smartcentres.com/wp-content/uploads/2026/11/2026-11-04-Q3-2026-Press-Release.pdf — status=downloaded, bytes=2383321, pages=9
- Q3 2026 Management's Discussion and Analysis: `2026-Q3-MDA.pdf` — https://smartcentres.com/wp-content/uploads/2026/11/2026-Q3-MDA.pdf — status=downloaded, bytes=2505569, pages=65
- Q3 2026 condensed consolidated financial statements: `2026-Q3-Financial-Statements.pdf` — https://smartcentres.com/wp-content/uploads/2026/11/2026-Q3-Financial-Statements.pdf — status=downloaded, bytes=2357074, pages=34
- Q3 2026 investor presentation (URL path is /2026/05/ as published on the IR page): `2026-Q3-Investor-Presentation.pdf` — https://smartcentres.com/wp-content/uploads/2026/05/2026-Q3-Investor-Presentation.pdf — status=downloaded, bytes=7946910, pages=42
- Q2 2026 Management's Discussion and Analysis: `2026-Q2-MDA.pdf` — https://smartcentres.com/wp-content/uploads/2026/08/2026-Q2-MDA.pdf — status=downloaded, bytes=2507850, pages=67
- Q4 / year-end 2025 press release: `2026-02-11-2025-Q4-Press-Release.pdf` — https://smartcentres.com/wp-content/uploads/2026/02/2026-02-11-2025-Q4-Press-Release-1.pdf — status=downloaded, bytes=468383, pages=10
- November 2026 distribution announcement: `2026-11-17-November-2026-Distributions.pdf` — https://smartcentres.com/wp-content/uploads/2026/11/2026-11-17-November-2026-Distributions.pdf — status=downloaded, bytes=168599, pages=1
- 2025 Annual Information Form: `2025-SmartCentres-AIF.pdf` — https://smartcentres.com/wp-content/uploads/2026/03/2025-SmartCentres-AIF.pdf — status=downloaded, bytes=1119666, pages=105

## File inventory

See `01_data/data_inventory.csv` for path, size, row counts, columns and date ranges.

## Known issues and gaps

See `01_data/collection_issues.md`.


## Submission packaging note

This submission folder contains the tabular datasets (CSV/JSON/XLSX) only. HTML snapshots, extracted PDF text, Valet meta/observation JSON dumps and the PDF binaries themselves were left out of `01_data/raw/`. Official SmartCentres PDFs are listed in `01_data/smartcentres_pdf_urls.md`. A combined Excel workbook is at `01_data/SmartCentres_REIT_collected_data.xlsx`.
