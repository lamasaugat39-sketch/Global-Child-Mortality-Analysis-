# =========================================================
# GLOBAL CHILD MORTALITY VISUAL ANALYTICS
# SCRIPT 2: DATA INTEGRATION
# =========================================================
library(tidyverse)
project_dir <- getwd()
processed_dir <- file.path(
project_dir, "data", "processed"
)
# ---------------------------------------------------------
# 1. IMPORT CLEANED DATA
# ---------------------------------------------------------
mortality_clean <- read_csv(
file.path(processed_dir, "mortality_clean.csv")
)
dtp3_clean <- read_csv(
file.path(processed_dir, "dtp3_clean.csv")
)
income_clean <- read_csv(
file.path(processed_dir, "income_clean.csv")
)
# ---------------------------------------------------------
# 2. INTEGRATE DATASETS
# ---------------------------------------------------------
global_child_mortality_integrated <- mortality_clean %>%
select(
country_code,
country,
year,
mortality_rate
) %>%
left_join(
dtp3_clean %>%
select(country_code, year, dtp3),
by = c("country_code", "year")
) %>%
left_join(
income_clean %>%
select(country_code, year, income_per_capita),
by = c("country_code", "year")
) %>%
filter(
year >= 2010,
year <= 2024
) %>%
arrange(country, year)
# ---------------------------------------------------------
# 3. VALIDATE INTEGRATED DATA
# ---------------------------------------------------------
glimpse(global_child_mortality_integrated)
summary(global_child_mortality_integrated)
# Missing values
colSums(
is.na(global_child_mortality_integrated)
)
# Duplicate country-year records
global_child_mortality_integrated %>%
count(country_code, year) %>%
filter(n > 1)
# Country coverage
n_distinct(
global_child_mortality_integrated$country_code
)
# Year coverage
sort(
unique(global_child_mortality_integrated$year)
)
# ---------------------------------------------------------
# 4. EXPORT INTEGRATED DATA
# ---------------------------------------------------------
write_csv(
global_child_mortality_integrated,
file.path(
processed_dir,
"global_child_mortality_integrated.csv"
)
)
# =========================================================
# END OF SCRIPT 2
# =========================================================
