# ==============================================================================
# Script: 05_merge_or_create_analytical_tables.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Execute approved merges and establish distinct, non-redundant
#          analytical tables adhering to the project's DATA_MERGE_PLAN.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
})

message(">>> Starting Step 5: Executing Approved Merges & Building Analytical Tables...")

# ------------------------------------------------------------------------------
# Table 1: National Monthly Time Series Analytical Table
# ------------------------------------------------------------------------------
message("Building National Monthly Time Series Table...")
monthly_ts <- read_csv(here("data", "processed", "time_series_monthly.csv"), show_col_types = FALSE)

# Add quarter information for clean temporal aggregation
monthly_analytical <- monthly_ts |>
  mutate(
    quarter = paste0("Q", quarter(date)),
    is_peak_season = month %in% c("November", "December", "January", "February"),
    is_summer_trough = month %in% c("May", "June")
  )

write_csv(monthly_analytical, here("data", "processed", "analytical_national_monthly.csv"))
message("Saved: data/processed/analytical_national_monthly.csv (", nrow(monthly_analytical), " rows)")

# ------------------------------------------------------------------------------
# Table 2: Country-Wise Inbound Tourism Analytical Table
# ------------------------------------------------------------------------------
message("Building Country-Wise Analytical Table...")
country_df <- read_csv(here("data", "processed", "country_wise_tourism_processed.csv"), show_col_types = FALSE)

write_csv(country_df, here("data", "processed", "analytical_country_wise.csv"))
message("Saved: data/processed/analytical_country_wise.csv (", nrow(country_df), " rows)")

# ------------------------------------------------------------------------------
# Table 3: Heritage & Monument Spatial Analytical Table
# ------------------------------------------------------------------------------
message("Building Monument Spatial Analytical Table...")
monuments_df <- read_csv(here("data", "interim", "clean_monuments_interim.csv"), show_col_types = FALSE)

# Filter individual monuments and add heritage tourism share
monument_analytical <- monuments_df |>
  filter(!is_subtotal) |>
  mutate(
    total_visitors_2019_20 = domestic_2019_20 + foreign_2019_20,
    total_visitors_2020_21 = domestic_2020_21 + foreign_2020_21,
    foreign_share_2019_20 = ifelse(total_visitors_2019_20 > 0,
      round((foreign_2019_20 / total_visitors_2019_20) * 100, 2), 0
    ),
    foreign_share_2020_21 = ifelse(total_visitors_2020_21 > 0,
      round((foreign_2020_21 / total_visitors_2020_21) * 100, 2), 0
    ),
    # COVID shock magnitude on foreign vs domestic visitors
    pct_foreign_drop = pct_growth_foreign_calc,
    pct_domestic_drop = pct_growth_domestic_calc
  ) |>
  arrange(desc(foreign_2019_20))

write_csv(monument_analytical, here("data", "processed", "analytical_monuments.csv"))
message("Saved: data/processed/analytical_monuments.csv (", nrow(monument_analytical), " monuments)")

# ------------------------------------------------------------------------------
# Table 4: Historical Quarterly Analytical Table
# ------------------------------------------------------------------------------
message("Building Historical Quarterly Analytical Table...")
quarterly_df <- read_csv(here("data", "processed", "time_series_quarterly.csv"), show_col_types = FALSE)

write_csv(quarterly_df, here("data", "processed", "analytical_historical_quarterly.csv"))
message("Saved: data/processed/analytical_historical_quarterly.csv (", nrow(quarterly_df), " quarters)")

cat("\n================================================================\n")
cat(">>> Step 5: Analytical tables created successfully in data/processed/!\n")
cat("================================================================\n")
