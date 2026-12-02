-- =========================================================
-- GLOBAL CHILD MORTALITY VISUAL ANALYTICS
-- DATABASE SETUP: creates the database and the fact table
-- Run in MySQL Workbench (lightning bolt button).
-- This matches the table exported from the project database.
-- =========================================================
CREATE DATABASE IF NOT EXISTS global_child_mortality;
USE global_child_mortality;

-- One row per country per year (2010-2024).
-- The composite primary key (country_code, year) prevents duplicate records.
CREATE TABLE IF NOT EXISTS fact_child_mortality (
  country_code      VARCHAR(10)   NOT NULL,   -- ISO code, e.g. AFG
  country           VARCHAR(150)  NOT NULL,   -- country name
  year              SMALLINT      NOT NULL,   -- 2010 to 2024
  mortality_rate    DECIMAL(12,4) DEFAULT NULL, -- under-5 mortality (%)
  dtp3              DECIMAL(12,4) DEFAULT NULL, -- DTP3 coverage (%)
  income_per_capita DECIMAL(18,4) DEFAULT NULL, -- GNI per capita
  created_at        TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP, -- load time
  PRIMARY KEY (country_code, year),
  KEY idx_year (year),            -- speeds up filtering by year
  KEY idx_country (country_code) -- speeds up filtering by country
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Validation
SELECT COUNT(*) AS total_records FROM fact_child_mortality;
