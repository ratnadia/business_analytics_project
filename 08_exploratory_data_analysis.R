# ==============================================================================
# Script: 08_exploratory_data_analysis.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Conduct comprehensive exploratory data analysis across macro trends,
#          seasonality, country origins, COVID shock, and monument footfall.
#          Export professional summary tables to output/tables/.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(scales)
})

message(">>> Starting Step 8: Exploratory Data Analysis (EDA)...")

dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)

# Load final analytical datasets
monthly_df   <- read_csv(here("data", "final", "national_tourism_time_series.csv"), show_col_types = FALSE)
country_df   <- read_csv(here("data", "final", "country_wise_tourism.csv"), show_col_types = FALSE)
monument_df  <- read_csv(here("data", "final", "monument_visitors_analysis.csv"), show_col_types = FALSE)
quarterly_df <- read_csv(here("data", "final", "quarterly_tourism_historical.csv"), show_col_types = FALSE)

# ------------------------------------------------------------------------------
# 1. Annual Inbound Tourism Trend Summary
# ------------------------------------------------------------------------------
message("Generating Annual Inbound Tourism Summary...")

baseline_2019_total <- monthly_df |>
  filter(year == 2019) |>
  pull(tourist_arrivals) |>
  sum()

annual_summary <- monthly_df |>
  group_by(year) |>
  summarise(
    total_arrivals = sum(tourist_arrivals),
    avg_monthly_arrivals = round(mean(tourist_arrivals), 0),
    min_month_arrivals = min(tourist_arrivals),
    max_month_arrivals = max(tourist_arrivals),
    .groups = "drop"
  ) |>
  mutate(
    yoy_growth_pct = round(((total_arrivals - lag(total_arrivals)) / lag(total_arrivals)) * 100, 2),
    recovery_vs_2019_pct = round((total_arrivals / baseline_2019_total) * 100, 2),
    phase = case_when(
      year == 2019 ~ "Pre-COVID Peak",
      year %in% c(2020, 2021) ~ "Pandemic Collapse",
      year == 2022 ~ "Reopening Rebound",
      year >= 2023 ~ "Sustained Recovery"
    )
  )

cat("\n--- Annual Summary of Inbound Foreign Tourist Arrivals (2019 - 2024) ---\n")
print(as.data.frame(annual_summary))
write_csv(annual_summary, here("output", "tables", "eda_annual_summary.csv"))

# ------------------------------------------------------------------------------
# 2. Seasonality Analysis: Monthly Inbound Flow
# ------------------------------------------------------------------------------
message("Generating Monthly Seasonality Profile...")

# Exclude pandemic collapse years (2020, 2021) for clean seasonality index
normal_years_monthly <- monthly_df |>
  filter(year %in% c(2019, 2023, 2024))

overall_monthly_mean <- mean(normal_years_monthly$tourist_arrivals)

seasonality_summary <- normal_years_monthly |>
  group_by(month_num, month) |>
  summarise(
    avg_arrivals = round(mean(tourist_arrivals), 0),
    min_arrivals = min(tourist_arrivals),
    max_arrivals = max(tourist_arrivals),
    .groups = "drop"
  ) |>
  arrange(month_num) |>
  mutate(
    seasonality_index = round((avg_arrivals / overall_monthly_mean) * 100, 1),
    seasonal_category = case_when(
      seasonality_index >= 120 ~ "High Peak Season (Winter)",
      seasonality_index >= 95  ~ "Moderate Season (Shoulder)",
      TRUE                    ~ "Low Season (Summer/Monsoon)"
    )
  )

cat("\n--- Monthly Inbound Seasonality Profile (Normal Years: 2019, 2023, 2024) ---\n")
print(as.data.frame(seasonality_summary))
write_csv(seasonality_summary, here("output", "tables", "eda_monthly_seasonality.csv"))

# ------------------------------------------------------------------------------
# 3. COVID Impact and Trajectory Analysis
# ------------------------------------------------------------------------------
message("Generating COVID Contraction and Trajectory Report...")

covid_trajectory <- monthly_df |>
  filter(year >= 2020) |>
  group_by(year) |>
  summarise(
    annual_arrivals = sum(tourist_arrivals),
    lost_arrivals_vs_2019 = baseline_2019_total - annual_arrivals,
    contraction_pct = round(((annual_arrivals - baseline_2019_total) / baseline_2019_total) * 100, 2),
    recovery_pct = round((annual_arrivals / baseline_2019_total) * 100, 2),
    .groups = "drop"
  )

cat("\n--- COVID Impact & Deficit Relative to 2019 Pre-Pandemic Baseline ---\n")
print(as.data.frame(covid_trajectory))
write_csv(covid_trajectory, here("output", "tables", "eda_covid_shock_and_recovery.csv"))

# ------------------------------------------------------------------------------
# 4. Top Source Markets & Regional Origin Shares
# ------------------------------------------------------------------------------
message("Generating Top Source Markets Summary...")

top_markets_wide <- country_df |>
  select(country, year, tourist_arrivals, market_share_pct) |>
  pivot_wider(
    names_from = year,
    values_from = c(tourist_arrivals, market_share_pct)
  ) |>
  arrange(desc(tourist_arrivals_2024))

cat("\n--- Top Source Markets Cross-Section ---\n")
print(as.data.frame(head(top_markets_wide, 10)))
write_csv(top_markets_wide, here("output", "tables", "eda_top_source_markets.csv"))

# Regional shares
regional_shares <- country_df |>
  group_by(year, macro_region) |>
  summarise(
    regional_arrivals = sum(tourist_arrivals),
    regional_share_pct = round(sum(market_share_pct), 2),
    .groups = "drop"
  ) |>
  arrange(year, desc(regional_share_pct))

write_csv(regional_shares, here("output", "tables", "eda_regional_shares.csv"))

# ------------------------------------------------------------------------------
# 5. Monument-Level Heritage Tourism Impact
# ------------------------------------------------------------------------------
message("Generating Monument Heritage Tourism Impact...")

top_monuments <- monument_df |>
  arrange(desc(foreign_2019_20)) |>
  head(15) |>
  select(
    circle,
    monument_name,
    foreign_2019_20,
    foreign_2020_21,
    pct_foreign_drop,
    domestic_2019_20,
    domestic_2020_21,
    pct_domestic_drop
  )

cat("\n--- Top 15 Monuments by Foreign Tourist Footfall & COVID Disruption ---\n")
print(as.data.frame(head(top_monuments, 8)))
write_csv(top_monuments, here("output", "tables", "eda_top_monuments_impact.csv"))

# ------------------------------------------------------------------------------
# 6. Historical Quarterly Seasonality Summary (2005 - 2016)
# ------------------------------------------------------------------------------
message("Generating Historical Quarterly Distribution Summary...")

quarterly_shares <- quarterly_df |>
  group_by(year) |>
  mutate(
    annual_total = sum(tourist_arrivals),
    quarter_share_pct = round((tourist_arrivals / annual_total) * 100, 2)
  ) |>
  group_by(quarter) |>
  summarise(
    avg_quarter_share_pct = round(mean(quarter_share_pct), 2),
    min_quarter_share_pct = min(quarter_share_pct),
    max_quarter_share_pct = max(quarter_share_pct),
    .groups = "drop"
  )

cat("\n--- Historical Quarterly Share Stability (2005 - 2016) ---\n")
print(as.data.frame(quarterly_shares))
write_csv(quarterly_shares, here("output", "tables", "eda_historical_quarterly_summary.csv"))

cat("\n================================================================\n")
cat(">>> Step 8: EDA completed! All tables saved to output/tables/.\n")
cat("================================================================\n")
