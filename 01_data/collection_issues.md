# Collection issues and gaps

Compiled: 2026-11-28 02:24:51 IST (Asia/Calcutta, IST).

## yfinance

- No ticker-level download failures were recorded.
- SRU-UN.TO is missing 17 trading days from 2015-07-08 to 2015-07-30 that are present for the peer REITs in Yahoo history. This looks like a source gap, not a download error. Do not fill it without a second source.
- ^GSPTSE is a price index: dividend and split files are expected to be empty.
- Yahoo `.info` and financial-statement coverage varies by ticker. Missing statement line items were left blank.
- Canadian REIT FFO, AFFO, occupancy and NAV are generally not in Yahoo financials; use issuer filings.

## Bank of Canada

- V39079: 2 missing values between 2015-01-01 and 2026-11-26. For daily series this is usually a holiday inside the Valet date list, or a series that starts later.
- V39079 coverage: 3092/3094 from 2015-01-01 to 2026-11-26.
- BD.CDN.5YR.DQ.YLD: 124 missing values between 2015-01-01 and 2026-11-26. For daily series this is usually a holiday inside the Valet date list, or a series that starts later.
- BD.CDN.5YR.DQ.YLD coverage: 2970/3094 from 2015-01-01 to 2026-11-26.
- BD.CDN.10YR.DQ.YLD: 124 missing values between 2015-01-01 and 2026-11-26. For daily series this is usually a holiday inside the Valet date list, or a series that starts later.
- BD.CDN.10YR.DQ.YLD coverage: 2970/3094 from 2015-01-01 to 2026-11-26.
- FXUSDCAD: 624 missing values between 2015-01-01 and 2026-11-26. For daily series this is usually a holiday inside the Valet date list, or a series that starts later.
- FXUSDCAD coverage: 2470/3094 from 2015-01-01 to 2026-11-26.
- V41690973 coverage: 142/142 from 2015-01-01 to 2026-10-01.
- STATIC_TOTALCPICHANGE coverage: 142/142 from 2015-01-01 to 2026-10-01.
- `FXUSDCAD` has no observations before 2017-01-03 in Valet; 2015-2016 coverage uses the discontinued noon series IEXE0101 in `boc_fx_combined.csv` (different convention — noon vs daily average).
- V39079 (policy rate) is missing 2022-08-02 and 2026-04-23 in the Valet extract.

## WOWA.ca

- The WOWA page historically carries a last-updated date in 2021-2022. Treat yields and prices as a sector snapshot with a stale as-of date, not as current market data. Cross-check against yfinance.
- Page text snippet: "REIT) in Canada This Page's Content Was Last Updated: August 2, 2022 WOWA ® Simply Know Your Options What You Should Know REITs allow you to invest in real estate without needing to manage a property."
- Page text snippet: "REIT) in Canada This Page's Content Was Last Updated: August 2, 2022 WOWA ® Simply Know Your Options What You Should Know REITs allow you to invest in real estate without needing to manage a property."
- Page text snippet: 'tion, dividend yield, and 5-year return as of August 23, 2021. REIT Symbol (TSX) Type Share Price Market Cap Yield Canadian Apartment Properties REIT (CAPREIT) CAR.UN Residential Apartments $60.70 $10'
- Page text snippet: 'tion, dividend yield, and 5-year return as of August 23, 2021. REIT Symbol (TSX) Type Share Price Market Cap Yield Canadian Apartment Properties REIT (CAPREIT) CAR.UN Residential Apartments $60.70 $10'

## SmartCentres

- Key PDFs downloaded and text-extracted without a hard failure (see document_index.csv).
- The IR-page KPI strip and the corporate overview paragraph may quote slightly different asset totals; both were kept.
- SEDAR+ was skipped (interactive portal / anti-bot). Official PDFs were taken from smartcentres.com instead.
- PDF text extraction can jumble table columns. Extracted text was used as an aid during tabulation and is not bundled; figures were confirmed in the official PDFs.


