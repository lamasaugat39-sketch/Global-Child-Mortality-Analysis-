USE global_child_mortality;

-- Average mortality by year
SELECT
year,
AVG(mortality_rate) AS mean_mortality
FROM fact_child_mortality
GROUP BY year
ORDER BY year;
-- Highest average mortality by country
SELECT
country,
AVG(mortality_rate) AS mean_mortality
FROM fact_child_mortality
GROUP BY country_code, country
ORDER BY mean_mortality DESC
LIMIT 10;
-- Average DTP3 coverage by year
SELECT
year,
AVG(dtp3) AS mean_dtp3
FROM fact_child_mortality
GROUP BY year
ORDER BY year;
-- Average income by country
SELECT
country,
AVG(income_per_capita) AS mean_income
FROM fact_child_mortality
GROUP BY country_code, country
ORDER BY mean_income DESC;
-- Country-level indicator summary
SELECT
country,
AVG(mortality_rate) AS mean_mortality,
AVG(dtp3) AS mean_dtp3,
AVG(income_per_capita) AS mean_income
FROM fact_child_mortality
GROUP BY country_code, country
ORDER BY mean_mortality DESC;
-- Missing-data assessment
SELECT
year,
COUNT(*) AS observations,
SUM(mortality_rate IS NULL) AS missing_mortality,
SUM(dtp3 IS NULL) AS missing_dtp3,
SUM(income_per_capita IS NULL) AS missing_income
FROM fact_child_mortality
GROUP BY year
ORDER BY year;
