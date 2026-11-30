-- SmartCentres REIT pipeline schema
-- Compatible with MySQL 8 and MariaDB 10+/11.
-- Database: smartcentres_reit

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS fundamentals;
DROP TABLE IF EXISTS sector_snapshot;
DROP TABLE IF EXISTS monthly_metrics;
DROP TABLE IF EXISTS daily_price;
DROP TABLE IF EXISTS dividend;
DROP TABLE IF EXISTS macro_daily;
DROP TABLE IF EXISTS macro_monthly;
DROP TABLE IF EXISTS reit;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE reit (
    reit_id        SMALLINT UNSIGNED NOT NULL AUTO_INCREMENT,
    yahoo_ticker   VARCHAR(20)  NOT NULL,
    tsx_symbol     VARCHAR(20)  NOT NULL,
    name           VARCHAR(120) NOT NULL,
    role           ENUM('target','peer','sector_benchmark','equity_benchmark') NOT NULL,
    exchange       VARCHAR(20)  NOT NULL DEFAULT 'TSX',
    PRIMARY KEY (reit_id),
    UNIQUE KEY uk_reit_yahoo (yahoo_ticker),
    UNIQUE KEY uk_reit_tsx (tsx_symbol),
    KEY ix_reit_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE daily_price (
    price_id       INT UNSIGNED NOT NULL AUTO_INCREMENT,
    reit_id        SMALLINT UNSIGNED NOT NULL,
    price_date     DATE NOT NULL,
    open_price     DECIMAL(12,4) NULL,
    high_price     DECIMAL(12,4) NULL,
    low_price      DECIMAL(12,4) NULL,
    close_price    DECIMAL(12,4) NOT NULL,
    adj_close      DECIMAL(12,6) NULL,
    volume         BIGINT NULL,
    daily_price_return  DECIMAL(14,8) NULL,
    daily_total_return  DECIMAL(14,8) NULL,
    gap_flag       TINYINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '1 if this date is a known source gap (no observed price)',
    PRIMARY KEY (price_id),
    UNIQUE KEY uk_daily_price (reit_id, price_date),
    KEY ix_daily_price_date (price_date),
    CONSTRAINT fk_daily_price_reit FOREIGN KEY (reit_id) REFERENCES reit (reit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE dividend (
    dividend_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    reit_id        SMALLINT UNSIGNED NOT NULL,
    ex_date        DATE NOT NULL,
    amount         DECIMAL(12,6) NOT NULL,
    PRIMARY KEY (dividend_id),
    UNIQUE KEY uk_dividend (reit_id, ex_date, amount),
    KEY ix_dividend_date (ex_date),
    CONSTRAINT fk_dividend_reit FOREIGN KEY (reit_id) REFERENCES reit (reit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE macro_daily (
    macro_date     DATE NOT NULL,
    policy_rate    DECIMAL(8,4) NULL COMMENT 'Bank of Canada overnight target, percent (V39079)',
    yld_5y         DECIMAL(8,4) NULL COMMENT 'GoC 5-year benchmark yield, percent',
    yld_10y        DECIMAL(8,4) NULL COMMENT 'GoC 10-year benchmark yield, percent',
    fx_usdcad      DECIMAL(10,6) NULL,
    fx_source      VARCHAR(20) NULL COMMENT 'FXUSDCAD (daily average) or IEXE0101 (noon fallback)',
    PRIMARY KEY (macro_date),
    KEY ix_macro_daily_10y (yld_10y)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE macro_monthly (
    month_end      DATE NOT NULL,
    policy_rate    DECIMAL(8,4) NULL,
    yld_5y         DECIMAL(8,4) NULL,
    yld_10y        DECIMAL(8,4) NULL,
    fx_usdcad      DECIMAL(10,6) NULL,
    fx_source      VARCHAR(20) NULL,
    cpi_index      DECIMAL(10,4) NULL COMMENT 'Total CPI, 2002=100 (V41690973)',
    cpi_yoy        DECIMAL(8,4) NULL COMMENT 'CPI year-over-year percent (STATIC_TOTALCPICHANGE)',
    PRIMARY KEY (month_end)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE monthly_metrics (
    monthly_id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
    reit_id              SMALLINT UNSIGNED NOT NULL,
    month_end            DATE NOT NULL,
    close_price          DECIMAL(12,4) NOT NULL,
    adj_close            DECIMAL(12,6) NULL,
    volume               BIGINT NULL,
    monthly_price_return DECIMAL(14,8) NULL,
    monthly_total_return DECIMAL(14,8) NULL,
    cumul_total_return   DECIMAL(16,8) NULL COMMENT 'Cumulative total return from 2015-08 window start, wealth-1',
    wealth_index         DECIMAL(16,8) NULL COMMENT 'Starts at 1 at the beginning of the 2015-08 window',
    trailing_12m_distributions DECIMAL(12,6) NULL,
    trailing_12m_yield   DECIMAL(10,6) NULL COMMENT 'TTM distributions / month-end close',
    PRIMARY KEY (monthly_id),
    UNIQUE KEY uk_monthly_metrics (reit_id, month_end),
    KEY ix_monthly_month (month_end),
    CONSTRAINT fk_monthly_metrics_reit FOREIGN KEY (reit_id) REFERENCES reit (reit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE fundamentals (
    fund_id          INT UNSIGNED NOT NULL AUTO_INCREMENT,
    reit_id          SMALLINT UNSIGNED NOT NULL,
    as_of_date       DATE NOT NULL,
    period_type      VARCHAR(32) NOT NULL,
    metric           VARCHAR(80) NOT NULL,
    value            DECIMAL(18,6) NOT NULL,
    unit             VARCHAR(80) NULL,
    source_document  VARCHAR(160) NULL,
    source_url       VARCHAR(400) NULL,
    source_location  VARCHAR(400) NULL,
    document_date    DATE NULL,
    notes            TEXT NULL,
    PRIMARY KEY (fund_id),
    UNIQUE KEY uk_fundamentals (reit_id, as_of_date, period_type, metric),
    KEY ix_fundamentals_metric (metric, as_of_date),
    CONSTRAINT fk_fundamentals_reit FOREIGN KEY (reit_id) REFERENCES reit (reit_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE sector_snapshot (
    snapshot_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
    reit_id        SMALLINT UNSIGNED NULL COMMENT 'Matched to reit where the TSX symbol is in the study set',
    source         VARCHAR(40) NOT NULL DEFAULT 'WOWA.ca',
    as_of_date     DATE NOT NULL COMMENT 'WOWA table is dated 2021-08-23',
    reit_name      VARCHAR(160) NOT NULL,
    tsx_symbol     VARCHAR(20) NULL,
    reit_type      VARCHAR(80) NULL,
    share_price    DECIMAL(12,4) NULL,
    market_cap_text VARCHAR(40) NULL,
    yield_pct      DECIMAL(8,4) NULL,
    PRIMARY KEY (snapshot_id),
    KEY ix_sector_symbol (tsx_symbol),
    KEY ix_sector_asof (as_of_date),
    CONSTRAINT fk_sector_reit FOREIGN KEY (reit_id) REFERENCES reit (reit_id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
