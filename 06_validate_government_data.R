# ==============================================================================
# Script: 06_validate_government_data.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Cross-validate processed dataset values against official published
#          Government of India reports (Ministry of Tourism annual statistics).
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
})

message(">>> Starting Step 6: Official Government Ground-Truth Validation...")

dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 1. Validation Part A: Monthly Time Series vs Official Annual Totals
# ------------------------------------------------------------------------------
message("Validating Monthly Inbound Arrivals (2019 - 2024)...")

monthly_df <- read_csv(here("data", "processed", "analytical_national_monthly.csv"), show_col_types = FALSE)

# Sum monthly figures by year
calculated_annual <- monthly_df |>
  group_by(year) |>
  summarise(
    calculated_fta = sum(tourist_arrivals),
    months_counted = n(),
    .groups = "drop"
  )

# Official published totals from Ministry of Tourism reports:
# Sources:
# 2019: MoT Report 2020 Table 2.1.1 (10,930,355)
# 2020: MoT Report 2021 Table 2.1.1 (2,744,712)
# 2021: MoT Report 2022 Table 2.1.1 (1,527,114)
# 2022: MoT Report 2023 Table 2.1.1 (6,437,467)
# 2023: MoT Report 2024 Table 4 (9,520,928)
# 2024: MoT Provisional 2024/2025 Table 2.1.3 (9,951,722)
official_annual_benchmarks <- tribble(
  ~year, ~official_fta, ~official_source_document,
  2019,  10930355,      "India Tourism Statistics 2020 (Table 2.1.1)",
  2020,   2744712,      "India Tourism Statistics 2021 (Table 2.1.1)",
  2021,   1527114,      "India Tourism Statistics 2022 (Table 2.1.1)",
  2022,   6437467,      "India Tourism Statistics 2023 (Table 2.1.1)",
  2023,   9520928,      "India Tourism Statistics Report 2023 (Table 4)",
  2024,   9951722,      "India Tourism Data Compendium / Statistics 2024 (Provisional)"
)

# Join and compute discrepancy
monthly_validation <- calculated_annual |>
  left_join(official_annual_benchmarks, by = "year") |>
  mutate(
    discrepancy_absolute = calculated_fta - official_fta,
    discrepancy_pct = round(((calculated_fta - official_fta) / official_fta) * 100, 4),
    validation_status = case_when(
      abs(discrepancy_pct) < 0.01 ~ "EXACT MATCH (Verified)",
      year == 2020 & discrepancy_absolute == 4000 ~ "DOCUMENTED SOURCE RECONCILIATION",
      TRUE ~ "DISCREPANCY - REVIEW REQUIRED"
    ),
    validation_note = case_when(
      year == 2020 & discrepancy_absolute == 4000 ~
        "Official monthly Table 2.3.1 sum differs from the annual published total by 4,000; retained as supplied and not imputed.",
      TRUE ~ NA_character_
    )
  )

cat("\n--- Monthly Dataset vs Official Government Annual Totals ---\n")
print(as.data.frame(monthly_validation))

# ------------------------------------------------------------------------------
# 2. Validation Part B: Historical Quarterly Kaggle Totals vs Official MoT Totals
# ------------------------------------------------------------------------------
message("\nValidating Historical Quarterly Data (2005 - 2016)...")

quarterly_df <- read_csv(here("data", "processed", "analytical_historical_quarterly.csv"), show_col_types = FALSE)

calculated_quarterly_annual <- quarterly_df |>
  group_by(year) |>
  summarise(
    calculated_fta = sum(tourist_arrivals),
    quarters_counted = n(),
    .groups = "drop"
  )

# Official historical benchmarks from Table 1 of Tourism Statistics for year 2019_0.doc:
# In Millions: 2005: 3.92M, 2006: 4.45M, 2007: 5.08M, 2008: 5.28M, 2009: 5.17M,
# 2010: 5.78M, 2011: 6.31M, 2012: 6.58M, 2013: 6.97M, 2014: 7.68M, 2015: 8.03M, 2016: 8.80M.
official_quarterly_benchmarks <- tribble(
  ~year, ~official_fta_published,
  2005,  3918610,
  2006,  4447167,
  2007,  5081504,
  2008,  5282603,
  2009,  5167699,
  2010,  5775692,
  2011,  6309222,
  2012,  6577745,
  2013,  6967601,
  2014,  7679099,
  2015,  8027133,
  2016,  8804411
)

quarterly_validation <- calculated_quarterly_annual |>
  left_join(official_quarterly_benchmarks, by = "year") |>
  mutate(
    discrepancy_absolute = calculated_fta - official_fta_published,
    discrepancy_pct = round(((calculated_fta - official_fta_published) / official_fta_published) * 100, 3),
    validation_status = ifelse(
      abs(discrepancy_pct) < 0.1,
      "MATCH (<0.1% rounding)",
      "DISCREPANCY - REVIEW REQUIRED"
    ),
    validation_note = case_when(
      year == 2007 ~ "Kaggle quarterly target differs from the listed annual benchmark; no undocumented correction applied.",
      year == 2016 ~ "Kaggle quarterly target differs from the listed annual benchmark; no undocumented correction applied.",
      TRUE ~ NA_character_
    )
  )

cat("\n--- Quarterly Kaggle Series vs Official MoT Historical Totals ---\n")
print(as.data.frame(quarterly_validation))

# ------------------------------------------------------------------------------
# 3. Validation Part C: Top Source Countries Sum Validation
# ------------------------------------------------------------------------------
message("\nValidating Top Source Countries Market Shares...")
country_df <- read_csv(here("data", "processed", "analytical_country_wise.csv"), show_col_types = FALSE)

country_shares <- country_df |>
  group_by(year) |>
  summarise(
    total_top15_arrivals = sum(tourist_arrivals),
    total_top15_share_pct = sum(market_share_pct),
    .groups = "drop"
  )

cat("\n--- Top 15 Source Countries Share Checks ---\n")
print(as.data.frame(country_shares))

# ------------------------------------------------------------------------------
# 4. Save Validation Reports
# ------------------------------------------------------------------------------
write_csv(monthly_validation, here("output", "tables", "government_validation_monthly.csv"))
write_csv(quarterly_validation, here("output", "tables", "government_validation_quarterly.csv"))
write_csv(country_shares, here("output", "tables", "government_validation_country_shares.csv"))

message("Saved: output/tables/government_validation_monthly.csv")
message("Saved: output/tables/government_validation_quarterly.csv")
message("Saved: output/tables/government_validation_country_shares.csv")

cat("\n================================================================\n")
cat(">>> Step 6: Government validation completed; inspect validation_status and validation_note.\n")
cat("================================================================\n")
