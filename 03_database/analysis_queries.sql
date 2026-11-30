-- Analysis queries for smartcentres_reit
-- Window: August 2015 (first month after the unfilled SRU Yahoo gap) through the latest month-end.
-- Run from the project root after notebooks/02_load_mysql.ipynb has loaded the database.

-- 1) Peer comparison: cumulative total return (distributions reinvested) since 2015-08
SELECT
    r.tsx_symbol,
    r.name,
    r.role,
    MIN(m.month_end) AS window_start,
    MAX(m.month_end) AS window_end,
    COUNT(m.monthly_total_return) AS n_months,
    ROUND(endw.wealth_index - 1, 4) AS total_return,
    ROUND(POW(endw.wealth_index, 12 / COUNT(m.monthly_total_return)) - 1, 4) AS cagr
FROM monthly_metrics m
JOIN reit r ON r.reit_id = m.reit_id
JOIN (
    SELECT reit_id, MAX(month_end) AS month_end
    FROM monthly_metrics
    WHERE month_end >= '2015-08-31' AND wealth_index IS NOT NULL
    GROUP BY reit_id
) last_m ON last_m.reit_id = m.reit_id
JOIN monthly_metrics endw
    ON endw.reit_id = last_m.reit_id AND endw.month_end = last_m.month_end
WHERE m.month_end >= '2015-08-31'
  AND m.wealth_index IS NOT NULL
GROUP BY r.tsx_symbol, r.name, r.role, endw.wealth_index
ORDER BY FIELD(r.role, 'target', 'peer', 'sector_benchmark', 'equity_benchmark'), total_return DESC;

-- 2) Trailing-12-month distribution yield at the latest month-end
SELECT
    r.tsx_symbol,
    r.role,
    m.month_end,
    ROUND(m.close_price, 4) AS close_price,
    ROUND(m.trailing_12m_distributions, 4) AS ttm_distributions,
    ROUND(m.trailing_12m_yield, 4) AS ttm_yield
FROM monthly_metrics m
JOIN reit r ON r.reit_id = m.reit_id
JOIN (
    SELECT reit_id, MAX(month_end) AS month_end
    FROM monthly_metrics
    GROUP BY reit_id
) latest ON latest.reit_id = m.reit_id AND latest.month_end = m.month_end
ORDER BY FIELD(r.role, 'target', 'peer', 'sector_benchmark', 'equity_benchmark'), ttm_yield DESC;

-- 3) Annualised volatility of monthly total returns (Aug 2015+)
SELECT
    r.tsx_symbol,
    r.role,
    COUNT(m.monthly_total_return) AS n_months,
    ROUND(STDDEV_SAMP(m.monthly_total_return) * SQRT(12), 4) AS ann_vol
FROM monthly_metrics m
JOIN reit r ON r.reit_id = m.reit_id
WHERE m.month_end >= '2015-08-31'
  AND m.monthly_total_return IS NOT NULL
GROUP BY r.tsx_symbol, r.role
ORDER BY FIELD(r.role, 'target', 'peer', 'sector_benchmark', 'equity_benchmark'), ann_vol;

-- 4) Maximum drawdown of the Aug-2015 wealth index
WITH peaks AS (
    SELECT
        m.reit_id,
        m.month_end,
        m.wealth_index,
        MAX(m.wealth_index) OVER (PARTITION BY m.reit_id ORDER BY m.month_end) AS peak_wealth
    FROM monthly_metrics m
    WHERE m.month_end >= '2015-08-31'
      AND m.wealth_index IS NOT NULL
)
SELECT
    r.tsx_symbol,
    r.role,
    ROUND(MIN(p.wealth_index / p.peak_wealth - 1), 4) AS max_drawdown
FROM peaks p
JOIN reit r ON r.reit_id = p.reit_id
GROUP BY r.tsx_symbol, r.role
ORDER BY max_drawdown;

-- 5) Beta of monthly total returns versus XRE.TO and versus the S&P/TSX Composite
WITH xre AS (
    SELECT m.month_end, m.monthly_total_return AS r_xre
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    WHERE r.tsx_symbol = 'XRE'
      AND m.month_end >= '2015-08-31'
      AND m.monthly_total_return IS NOT NULL
),
tsx AS (
    SELECT m.month_end, m.monthly_total_return AS r_tsx
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    WHERE r.tsx_symbol = '^GSPTSE'
      AND m.month_end >= '2015-08-31'
      AND m.monthly_total_return IS NOT NULL
),
joined AS (
    SELECT
        r.tsx_symbol,
        r.role,
        m.monthly_total_return AS r_i,
        x.r_xre,
        t.r_tsx
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    JOIN xre x ON x.month_end = m.month_end
    JOIN tsx t ON t.month_end = m.month_end
    WHERE m.month_end >= '2015-08-31'
      AND m.monthly_total_return IS NOT NULL
)
SELECT
    tsx_symbol,
    role,
    ROUND( (SUM(r_i * r_xre) - SUM(r_i) * SUM(r_xre) / COUNT(*)) / NULLIF(SUM(r_xre * r_xre) - SUM(r_xre) * SUM(r_xre) / COUNT(*), 0) , 4) AS beta_xre,
    ROUND( (SUM(r_i * r_tsx) - SUM(r_i) * SUM(r_tsx) / COUNT(*)) / NULLIF(SUM(r_tsx * r_tsx) - SUM(r_tsx) * SUM(r_tsx) / COUNT(*), 0) , 4) AS beta_tsx
FROM joined
GROUP BY tsx_symbol, role
ORDER BY FIELD(role, 'target', 'peer', 'sector_benchmark', 'equity_benchmark');

-- 6) Combined peer scorecard (joins queries 1-5 into one comparison table)
WITH ret AS (
    SELECT r.reit_id, r.tsx_symbol, r.name, r.role,
           COUNT(m.monthly_total_return) AS n_months,
           endw.wealth_index - 1 AS total_return,
           POW(endw.wealth_index, 12 / COUNT(m.monthly_total_return)) - 1 AS cagr,
           STDDEV_SAMP(m.monthly_total_return) * SQRT(12) AS ann_vol
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    JOIN (
        SELECT reit_id, MAX(month_end) AS month_end
        FROM monthly_metrics
        WHERE month_end >= '2015-08-31' AND wealth_index IS NOT NULL
        GROUP BY reit_id
    ) last_m ON last_m.reit_id = m.reit_id
    JOIN monthly_metrics endw
        ON endw.reit_id = last_m.reit_id AND endw.month_end = last_m.month_end
    WHERE m.month_end >= '2015-08-31' AND m.wealth_index IS NOT NULL
    GROUP BY r.reit_id, r.tsx_symbol, r.name, r.role, endw.wealth_index
),
dd AS (
    SELECT reit_id, MIN(wealth_index / peak_wealth - 1) AS max_drawdown
    FROM (
        SELECT reit_id, wealth_index,
               MAX(wealth_index) OVER (PARTITION BY reit_id ORDER BY month_end) AS peak_wealth
        FROM monthly_metrics
        WHERE month_end >= '2015-08-31' AND wealth_index IS NOT NULL
    ) x
    GROUP BY reit_id
),
yld AS (
    SELECT m.reit_id, m.trailing_12m_yield, m.close_price, m.month_end
    FROM monthly_metrics m
    JOIN (
        SELECT reit_id, MAX(month_end) AS month_end
        FROM monthly_metrics
        GROUP BY reit_id
    ) l ON l.reit_id = m.reit_id AND l.month_end = m.month_end
),
xre AS (
    SELECT month_end, monthly_total_return AS r_xre
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    WHERE r.tsx_symbol = 'XRE' AND month_end >= '2015-08-31' AND monthly_total_return IS NOT NULL
),
tsx AS (
    SELECT month_end, monthly_total_return AS r_tsx
    FROM monthly_metrics m
    JOIN reit r ON r.reit_id = m.reit_id
    WHERE r.tsx_symbol = '^GSPTSE' AND month_end >= '2015-08-31' AND monthly_total_return IS NOT NULL
),
betas AS (
    SELECT m.reit_id,
           (SUM(m.monthly_total_return * x.r_xre) - SUM(m.monthly_total_return) * SUM(x.r_xre) / COUNT(*))
             / NULLIF(SUM(x.r_xre * x.r_xre) - SUM(x.r_xre) * SUM(x.r_xre) / COUNT(*), 0) AS beta_xre,
           (SUM(m.monthly_total_return * t.r_tsx) - SUM(m.monthly_total_return) * SUM(t.r_tsx) / COUNT(*))
             / NULLIF(SUM(t.r_tsx * t.r_tsx) - SUM(t.r_tsx) * SUM(t.r_tsx) / COUNT(*), 0) AS beta_tsx
    FROM monthly_metrics m
    JOIN xre x ON x.month_end = m.month_end
    JOIN tsx t ON t.month_end = m.month_end
    WHERE m.month_end >= '2015-08-31' AND m.monthly_total_return IS NOT NULL
    GROUP BY m.reit_id
)
SELECT
    ret.tsx_symbol,
    ret.name,
    ret.role,
    ret.n_months,
    ROUND(ret.total_return, 4) AS total_return,
    ROUND(ret.cagr, 4) AS cagr,
    ROUND(yld.trailing_12m_yield, 4) AS ttm_yield,
    ROUND(ret.ann_vol, 4) AS ann_vol,
    ROUND(dd.max_drawdown, 4) AS max_drawdown,
    ROUND(betas.beta_xre, 4) AS beta_xre,
    ROUND(betas.beta_tsx, 4) AS beta_tsx,
    ROUND(yld.close_price, 4) AS last_close
FROM ret
JOIN dd ON dd.reit_id = ret.reit_id
JOIN yld ON yld.reit_id = ret.reit_id
JOIN betas ON betas.reit_id = ret.reit_id
ORDER BY FIELD(ret.role, 'target', 'peer', 'sector_benchmark', 'equity_benchmark'), ret.cagr DESC;

-- 7) SmartCentres unit price versus Bank of Canada policy rate and 10-year GoC yield
SELECT
    m.month_end,
    ROUND(m.close_price, 4) AS sru_close,
    ROUND(m.trailing_12m_yield, 4) AS sru_ttm_yield,
    mm.policy_rate,
    mm.yld_5y,
    mm.yld_10y,
    mm.cpi_yoy,
    ROUND(m.trailing_12m_yield * 100 - mm.yld_10y, 2) AS yield_spread_vs_10y_pp
FROM monthly_metrics m
JOIN reit r ON r.reit_id = m.reit_id
LEFT JOIN macro_monthly mm ON mm.month_end = m.month_end
WHERE r.tsx_symbol = 'SRU.UN'
  AND m.month_end >= '2015-08-31'
ORDER BY m.month_end;

-- 8) Valuation versus latest reported diluted NAV (timing: NAV is 30 Sep 2026, price is the latest month-end)
SELECT
    r.tsx_symbol,
    yld.month_end AS price_month_end,
    ROUND(yld.close_price, 4) AS close_price,
    f.as_of_date AS nav_as_of,
    ROUND(f.value, 4) AS nav_per_unit_diluted,
    ROUND(yld.close_price / f.value, 4) AS price_to_nav,
    ROUND(1 - yld.close_price / f.value, 4) AS discount_to_nav,
    f.source_document,
    f.source_url
FROM reit r
JOIN (
    SELECT m.reit_id, m.close_price, m.month_end
    FROM monthly_metrics m
    JOIN (
        SELECT reit_id, MAX(month_end) AS month_end
        FROM monthly_metrics
        GROUP BY reit_id
    ) l ON l.reit_id = m.reit_id AND l.month_end = m.month_end
) yld ON yld.reit_id = r.reit_id
JOIN fundamentals f ON f.reit_id = r.reit_id
    AND f.metric = 'nav_per_unit_diluted'
    AND f.period_type = 'point_in_time'
    AND f.as_of_date = (
        SELECT MAX(as_of_date)
        FROM fundamentals
        WHERE reit_id = r.reit_id
          AND metric = 'nav_per_unit_diluted'
          AND period_type = 'point_in_time'
    )
WHERE r.tsx_symbol = 'SRU.UN';

-- 9) SmartCentres issuer fundamentals over time (occupancy, leverage, NAV, FFO, payout)
SELECT
    as_of_date,
    period_type,
    metric,
    value,
    unit,
    source_document,
    document_date
FROM fundamentals f
JOIN reit r ON r.reit_id = f.reit_id
WHERE r.tsx_symbol = 'SRU.UN'
  AND metric IN (
        'number_of_properties',
        'occupancy_in_place_and_committed',
        'nav_per_unit_diluted',
        'debt_to_aggregate_assets',
        'adjusted_debt_to_adjusted_ebitda',
        'ffo_per_unit_diluted',
        'affo_per_unit_diluted',
        'affo_payout_ratio'
  )
ORDER BY metric, as_of_date, period_type;

-- 10) Stale WOWA (23 Aug 2021) yield/price versus the latest market snapshot for the study set
SELECT
    s.tsx_symbol,
    s.reit_name,
    s.as_of_date AS wowa_as_of,
    ROUND(s.share_price, 4) AS wowa_price,
    ROUND(s.yield_pct, 2) AS wowa_yield_pct,
    latest.month_end AS latest_month,
    ROUND(latest.close_price, 4) AS latest_price,
    ROUND(latest.trailing_12m_yield * 100, 2) AS latest_ttm_yield_pct
FROM sector_snapshot s
JOIN reit r ON r.reit_id = s.reit_id
JOIN (
    SELECT m.reit_id, m.close_price, m.trailing_12m_yield, m.month_end
    FROM monthly_metrics m
    JOIN (
        SELECT reit_id, MAX(month_end) AS month_end
        FROM monthly_metrics
        GROUP BY reit_id
    ) l ON l.reit_id = m.reit_id AND l.month_end = m.month_end
) latest ON latest.reit_id = s.reit_id
ORDER BY s.tsx_symbol;
