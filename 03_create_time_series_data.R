# ==============================================================================
# Script: 03_create_time_series_data.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Build analytical time-series structures (monthly and quarterly),
#          validate continuity, compute growth rates and COVID recovery indices.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(lubridate)
  library(zoo)
})

message(">>> Starting Step 3: Time Series Structuring & Indicator Engineering...")

dir.create(here("data", "processed"), recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 1. Process Monthly Time Series (2019 - 2024)
# ------------------------------------------------------------------------------
monthly_df <- read_csv(here("data", "interim", "clean_monthly_interim.csv"), show_col_types = FALSE)

# Verify continuity: Ensure exactly 72 consecutive months from Jan 2019 to Dec 2024
expected_dates <- seq.Date(from = as.Date("2019-01-01"), to = as.Date("2024-12-01"), by = "month")
actual_dates <- as.Date(monthly_df$date)

if (length(actual_dates) == length(expected_dates) && all(actual_dates == expected_dates)) {
  message("VERIFIED: Monthly time series is 100% continuous (72/72 months present, zero gaps).")
} else {
  warning("Discrepancy detected in expected vs actual date sequence!")
}

# Baseline 2019 monthly lookup for recovery tracking
base_2019 <- monthly_df |>
  filter(year == 2019) |>
  select(month_num, fta_2019 = tourist_arrivals)

# Feature engineering on monthly series
monthly_processed <- monthly_df |>
  arrange(date) |>
  left_join(base_2019, by = "month_num") |>
  mutate(
    # Year-over-Year Growth (% change over same month of previous year)
    yoy_growth = round(((tourist_arrivals - lag(tourist_arrivals, 12)) / lag(tourist_arrivals, 12)) * 100, 2),
    
    # Month-over-Month Growth (% change over previous consecutive month)
    mom_growth = round(((tourist_arrivals - lag(tourist_arrivals, 1)) / lag(tourist_arrivals, 1)) * 100, 2),
    
    # COVID Period Classification:
    # 1. Pre-COVID: Jan 2019 - Feb 2020
    # 2. COVID Contraction: Mar 2020 - Feb 2022 (travel restrictions / air bubbles)
    # 3. Post-COVID Recovery: Mar 2022 onwards (resumption of scheduled flights)
    covid_period = case_when(
      date < as.Date("2020-03-01") ~ "Pre-COVID Baseline",
      date >= as.Date("2020-03-01") & date < as.Date("2022-03-01") ~ "COVID Shock & Restrictions",
      date >= as.Date("2022-03-01") ~ "Post-COVID Recovery"
    ),
    
    # Recovery Ratio vs 2019 Pre-Pandemic Baseline (%)
    recovery_pct_2019 = round((tourist_arrivals / fta_2019) * 100, 2),
    
    # 12-Month Trailing Moving Sum (smoothes seasonal volatility)
    trailing_12m_sum = rollapply(tourist_arrivals, width = 12, FUN = sum, fill = NA, align = "right")
  ) |>
  select(
    date,
    year,
    month,
    month_num,
    tourist_arrivals,
    measure,
    covid_period,
    yoy_growth,
    mom_growth,
    recovery_pct_2019,
    trailing_12m_sum,
    source
  )

write_csv(monthly_processed, here("data", "processed", "time_series_monthly.csv"))
message("Saved: data/processed/time_series_monthly.csv (", nrow(monthly_processed), " observations)")

# ------------------------------------------------------------------------------
# 2. Process Historical Quarterly Series (2005 - 2016)
# ------------------------------------------------------------------------------
quarterly_df <- read_csv(here("data", "interim", "clean_quarterly_interim.csv"), show_col_types = FALSE)

# Compute YoY quarterly growth and 4-quarter trailing sum
quarterly_processed <- quarterly_df |>
  arrange(date) |>
  mutate(
    yoy_growth = round(((tourist_arrivals - lag(tourist_arrivals, 4)) / lag(tourist_arrivals, 4)) * 100, 2),
    trailing_4q_sum = rollapply(tourist_arrivals, width = 4, FUN = sum, fill = NA, align = "right")
  )

write_csv(quarterly_processed, here("data", "processed", "time_series_quarterly.csv"))
message("Saved: data/processed/time_series_quarterly.csv (", nrow(quarterly_processed), " observations)")

cat("\n================================================================\n")
cat(">>> Step 3: Time-series processing completed successfully!\n")
cat("================================================================\n")
