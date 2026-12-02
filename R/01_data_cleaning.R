# =========================================================
# GLOBAL CHILD MORTALITY VISUAL ANALYTICS
# SCRIPT 1: DATA CLEANING
# =========================================================
library(tidyverse)
library(janitor)
library(readr)
# Project directories
project_dir <- getwd()
raw_dir <- file.path(project_dir, "data", "raw")
processed_dir <- file.path(project_dir, "data", "processed")
dir.create(processed_dir, recursive = TRUE, showWarnings = FALSE)
# ---------------------------------------------------------
# 1. IMPORT RAW DATA
# ---------------------------------------------------------
mortality_raw <- read_csv(
file.path(raw_dir, "child_mortality.csv")
) %>%
clean_names()
dtp3_raw <- read_csv(
file.path(raw_dir, "dtp3_immunization.csv")
) %>%
clean_names()
income_raw <- read_csv(
file.path(raw_dir, "income_per_capita.csv")
) %>%
clean_names()
# ---------------------------------------------------------
# 2. CLEAN CHILD MORTALITY
# ---------------------------------------------------------
mortality_clean <- mortality_raw %>%
transmute(
country = entity,
country_code = code,
year = as.integer(year),
mortality_rate = as.numeric(child_mortality_rate)
) %>%
filter(
year >= 2010,
year <= 2024
) %>%
filter(!is.na(country_code)) %>%
distinct(country_code, year, .keep_all = TRUE)
# ---------------------------------------------------------
# 3. CLEAN DTP3 IMMUNIZATION
# ---------------------------------------------------------
dtp3_clean <- dtp3_raw %>%
transmute(
country = entity,
country_code = code,
year = as.integer(year),
dtp3 = as.numeric(
diphtheria_tetanus_pertussis_dtp3
)
) %>%
filter(
year >= 2010,
year <= 2024
) %>%
filter(!is.na(country_code)) %>%
distinct(country_code, year, .keep_all = TRUE)
# ---------------------------------------------------------
# 4. CLEAN INCOME DATA
# ---------------------------------------------------------
income_clean <- income_raw %>%
pivot_longer(
cols = matches("^x?20(1[0-9]|2[0-4])$"),
names_to = "year",
values_to = "income_per_capita"
) %>%
mutate(
year = as.integer(
str_remove(year, "^x")
),
income_per_capita = as.numeric(income_per_capita)
) %>%
filter(
year >= 2010,
year <= 2024
) %>%
filter(!is.na(code)) %>%
transmute(
country = country,
country_code = code,
year = year,
income_per_capita = income_per_capita
) %>%
distinct(country_code, year, .keep_all = TRUE)
# ---------------------------------------------------------
# 5. EXPORT CLEANED DATA
# ---------------------------------------------------------
write_csv(
mortality_clean,
file.path(processed_dir, "mortality_clean.csv")
)
write_csv(
dtp3_clean,
file.path(processed_dir, "dtp3_clean.csv")
)
write_csv(
income_clean,
file.path(processed_dir, "income_clean.csv")
)
# ---------------------------------------------------------
# 6. VALIDATION
# ---------------------------------------------------------
glimpse(mortality_clean)
glimpse(dtp3_clean)
glimpse(income_clean)
summary(mortality_clean$mortality_rate)
summary(dtp3_clean$dtp3)
summary(income_clean$income_per_capita)
# Check duplicates
mortality_clean %>%
count(country_code, year) %>%
filter(n > 1)
dtp3_clean %>%
count(country_code, year) %>%
filter(n > 1)
income_clean %>%
count(country_code, year) %>%
filter(n > 1)
# Check missing values
colSums(is.na(mortality_clean))
colSums(is.na(dtp3_clean))
colSums(is.na(income_clean))
# =========================================================
# END OF SCRIPT 1
# =========================================================
