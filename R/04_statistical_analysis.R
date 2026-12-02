# =========================================================
# GLOBAL CHILD MORTALITY VISUAL ANALYTICS
# SCRIPT 4: STATISTICAL ANALYSIS
# =========================================================
# Purpose : Descriptive statistics, annual trend, country ranking,
#           Pearson correlation, multiple regression with
#           diagnostics, and a country and year fixed-effects model.
# Input   : data/processed/global_child_mortality_integrated.csv
#           (created by R/02_data_integration.R)
# Output  : tables in output/tables, figures in output/figures
# Run from the project root folder (the folder that contains
# the R, data and sql folders).
# =========================================================

library(tidyverse)   # data handling and ggplot2
library(broom)       # turns model results into tidy tables
library(car)         # variance inflation factors (VIF)
library(lmtest)      # Breusch-Pagan test and coeftest()
library(sandwich)    # robust standard errors
library(plm)         # panel data / fixed-effects models

# ---------------------------------------------------------
# 0. FOLDERS AND DATA
# ---------------------------------------------------------
project_dir <- getwd()
tables_dir  <- file.path(project_dir, "output", "tables")
figures_dir <- file.path(project_dir, "output", "figures")
dir.create(tables_dir,  recursive = TRUE, showWarnings = FALSE)
dir.create(figures_dir, recursive = TRUE, showWarnings = FALSE)

data <- read_csv(
  file.path(project_dir, "data", "processed",
            "global_child_mortality_integrated.csv")
)

# ---------------------------------------------------------
# 1. DESCRIPTIVE STATISTICS
# ---------------------------------------------------------
# Mean, median, standard deviation, minimum and maximum of each
# indicator. Missing values are ignored (na.rm = TRUE), not set to 0.
descriptive_summary <- data %>%
  summarise(
    mortality_mean   = mean(mortality_rate, na.rm = TRUE),
    mortality_median = median(mortality_rate, na.rm = TRUE),
    mortality_sd     = sd(mortality_rate, na.rm = TRUE),
    mortality_min    = min(mortality_rate, na.rm = TRUE),
    mortality_max    = max(mortality_rate, na.rm = TRUE),
    dtp3_mean        = mean(dtp3, na.rm = TRUE),
    income_mean      = mean(income_per_capita, na.rm = TRUE)
  )
print(descriptive_summary)
write_csv(descriptive_summary, file.path(tables_dir, "overall_summary.csv"))

# ---------------------------------------------------------
# 2. ANNUAL TREND
# ---------------------------------------------------------
# Average child mortality for each year (simple average across
# countries, not weighted by population).
annual_trend <- data %>%
  group_by(year) %>%
  summarise(mean_mortality = mean(mortality_rate, na.rm = TRUE),
            .groups = "drop")
print(annual_trend)
write_csv(annual_trend, file.path(tables_dir, "annual_mortality_summary.csv"))

ggplot(annual_trend, aes(x = year, y = mean_mortality)) +
  geom_line() +
  geom_point() +
  labs(title = "Annual Mean Child Mortality Trends, 2010-2024",
       x = "Year", y = "Mean Child Mortality") +
  theme_minimal()
ggsave(file.path(figures_dir, "annual_mortality_trend.png"),
       width = 10, height = 6, dpi = 300)

# ---------------------------------------------------------
# 3. TOP 10 COUNTRIES BY AVERAGE MORTALITY
# ---------------------------------------------------------
top10_countries <- data %>%
  group_by(country) %>%
  summarise(mean_mortality = mean(mortality_rate, na.rm = TRUE),
            .groups = "drop") %>%
  arrange(desc(mean_mortality)) %>%
  slice_head(n = 10)
print(top10_countries)
write_csv(top10_countries, file.path(tables_dir, "top10_countries.csv"))

ggplot(top10_countries,
       aes(x = reorder(country, mean_mortality), y = mean_mortality)) +
  geom_col() +
  coord_flip() +
  labs(title = "Top 10 Countries by Average Child Mortality",
       x = "Country", y = "Mean Child Mortality") +
  theme_minimal()
ggsave(file.path(figures_dir, "top10_countries.png"),
       width = 10, height = 6, dpi = 300)

# ---------------------------------------------------------
# 4. PEARSON CORRELATION
# ---------------------------------------------------------
# Measures the strength and direction of linear association
# (-1 to +1). It shows association, not cause and effect.
cor_data <- data %>%
  select(mortality_rate, dtp3, income_per_capita)

correlation_matrix <- cor(cor_data,
                          use = "pairwise.complete.obs",
                          method = "pearson")
print(correlation_matrix)
write.csv(correlation_matrix,
          file.path(tables_dir, "correlation_matrix.csv"))

# Significance tests for each pair
cor.test(data$mortality_rate, data$dtp3, method = "pearson")
cor.test(data$mortality_rate, data$income_per_capita, method = "pearson")
cor.test(data$dtp3, data$income_per_capita, method = "pearson")

# ---------------------------------------------------------
# 5. MULTIPLE LINEAR REGRESSION
# ---------------------------------------------------------
# Model: mortality = b0 + b1 * DTP3 + b2 * income + error
model <- lm(mortality_rate ~ dtp3 + income_per_capita, data = data)
summary(model)

write_csv(tidy(model),
          file.path(tables_dir, "multiple_regression_coefficients.csv"))
write_csv(glance(model),
          file.path(tables_dir, "multiple_regression_statistics.csv"))

# ---------------------------------------------------------
# 6. REGRESSION DIAGNOSTICS
# ---------------------------------------------------------
# Variance inflation factors: check multicollinearity
# between the predictors.
vif(model)

# Breusch-Pagan test: checks whether the residual variance is
# constant. A small p-value means heteroskedasticity.
bptest(model)

# Robust standard errors (HC1): valid inference when the
# residual variance is not constant. Coefficients stay the same.
robust_results <- coeftest(model, vcov = vcovHC(model, type = "HC1"))
print(robust_results)

# ---------------------------------------------------------
# 7. COUNTRY AND YEAR FIXED-EFFECTS MODEL
# ---------------------------------------------------------
# Controls for differences between countries and for events that
# affect all countries in a given year. Still observational:
# it does not prove cause and effect.
panel_data <- pdata.frame(as.data.frame(data),
                          index = c("country_code", "year"))

fixed_model <- plm(mortality_rate ~ dtp3 + income_per_capita,
                   data   = panel_data,
                   model  = "within",
                   effect = "twoways")
summary(fixed_model)

# Cluster-robust standard errors (Arellano), clustered by country
fixed_robust <- coeftest(fixed_model,
                         vcov = vcovHC(fixed_model,
                                       method  = "arellano",
                                       type    = "HC1",
                                       cluster = "group"))
print(fixed_robust)

# =========================================================
# END OF SCRIPT 4
# =========================================================
