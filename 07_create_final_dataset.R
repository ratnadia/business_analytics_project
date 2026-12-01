# ==============================================================================
# Script: 07_create_final_dataset.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Generate the final validated analytical datasets in data/final/,
#          enforcing consistent naming conventions, data types, and documentation.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
})

message(">>> Starting Step 7: Publishing Final Analytical Datasets...")

dir.create(here("data", "final"), recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 1. Final Dataset 1: National Tourism Time Series (Monthly)
# ------------------------------------------------------------------------------
monthly_in <- read_csv(here("data", "processed", "analytical_national_monthly.csv"), show_col_types = FALSE)

final_monthly <- monthly_in |>
  select(
    date,
    year,
    quarter,
    month,
    month_num,
    tourist_arrivals,
    yoy_growth,
    mom_growth,
    recovery_pct_2019,
    trailing_12m_sum,
    covid_period,
    is_peak_season,
    is_summer_trough,
    measure,
    source
  )

write_csv(final_monthly, here("data", "final", "national_tourism_time_series.csv"))
message("Published: data/final/national_tourism_time_series.csv (", nrow(final_monthly), " rows)")

# ------------------------------------------------------------------------------
# 2. Final Dataset 2: Country-Wise Inbound Tourism
# ------------------------------------------------------------------------------
country_in <- read_csv(here("data", "processed", "analytical_country_wise.csv"), show_col_types = FALSE)

final_country <- country_in |>
  select(
    year,
    rank,
    country,
    macro_region,
    tourist_arrivals,
    market_share_pct,
    measure,
    source
  )

write_csv(final_country, here("data", "final", "country_wise_tourism.csv"))
message("Published: data/final/country_wise_tourism.csv (", nrow(final_country), " rows)")

# ------------------------------------------------------------------------------
# 3. Final Dataset 3: Heritage & Monument Visitors Analysis
# ------------------------------------------------------------------------------
monument_in <- read_csv(here("data", "processed", "analytical_monuments.csv"), show_col_types = FALSE)

final_monuments <- monument_in |>
  select(
    circle,
    monument_name,
    domestic_2019_20,
    foreign_2019_20,
    domestic_2020_21,
    foreign_2020_21,
    total_visitors_2019_20,
    total_visitors_2020_21,
    foreign_share_2019_20,
    foreign_share_2020_21,
    pct_foreign_drop,
    pct_domestic_drop
  )

write_csv(final_monuments, here("data", "final", "monument_visitors_analysis.csv"))
message("Published: data/final/monument_visitors_analysis.csv (", nrow(final_monuments), " rows)")

# ------------------------------------------------------------------------------
# 4. Final Dataset 4: Historical Quarterly Tourism (2005 - 2016)
# ------------------------------------------------------------------------------
quarterly_in <- read_csv(here("data", "processed", "analytical_historical_quarterly.csv"), show_col_types = FALSE)

final_quarterly <- quarterly_in |>
  select(
    date,
    year,
    quarter,
    tourist_arrivals,
    yoy_growth,
    trailing_4q_sum,
    measure,
    source
  )

write_csv(final_quarterly, here("data", "final", "quarterly_tourism_historical.csv"))
message("Published: data/final/quarterly_tourism_historical.csv (", nrow(final_quarterly), " rows)")

cat("\n================================================================\n")
cat(">>> Step 7: All 4 final analytical datasets published successfully!\n")
cat("================================================================\n")
