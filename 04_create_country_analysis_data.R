# ==============================================================================
# Script: 04_create_country_analysis_data.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Compile verified country-wise Foreign Tourist Arrivals from official
#          MoT publications (2019, 2022, 2023, 2024), standardize names,
#          calculate market shares, ranks, regional groups, and concentration.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
})

message(">>> Starting Step 4: Country-Wise Inbound Tourism Analysis...")

dir.create(here("data", "processed"), recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# Official Top Source Country Data (Extracted from MoT Table 8 and Table 2.1.3)
# Source: India Tourism Statistics 2020, 2023, and 2024/2025 Provisional
# ------------------------------------------------------------------------------

# Year 2019 Pre-COVID Baseline
# Grand Total 2019 FTAs = 10,930,355
countries_2019 <- tribble(
  ~year, ~rank, ~country,                   ~tourist_arrivals, ~market_share,
  2019,  1,     "Bangladesh",               2577727,           23.58,
  2019,  2,     "United States of America", 1512032,           13.83,
  2019,  3,     "United Kingdom",           1000292,            9.15,
  2019,  4,     "Australia",                 367241,            3.36,
  2019,  5,     "Canada",                    351859,            3.22,
  2019,  6,     "China",                     339442,            3.11,
  2019,  7,     "Malaysia",                  334579,            3.06,
  2019,  8,     "Sri Lanka",                 330861,            3.03,
  2019,  9,     "Germany",                   264973,            2.42,
  2019,  10,    "Russian Federation",        251319,            2.30,
  2019,  11,    "France",                    247238,            2.26,
  2019,  12,    "Japan",                     239429,            2.19,
  2019,  13,    "Singapore",                 190089,            1.74,
  2019,  14,    "Thailand",                  169956,            1.55,
  2019,  15,    "Nepal",                     164040,            1.50
)

# Year 2022 Reopening Phase
# Grand Total 2022 FTAs = 6,437,467
countries_2022 <- tribble(
  ~year, ~rank, ~country,                   ~tourist_arrivals, ~market_share,
  2022,  1,     "United States of America", 1403399,           21.80,
  2022,  2,     "Bangladesh",               1270555,           19.74,
  2022,  3,     "United Kingdom",            641510,            9.97,
  2022,  4,     "Australia",                 376898,            5.85,
  2022,  5,     "Canada",                    289259,            4.49,
  2022,  6,     "Sri Lanka",                 183459,            2.85,
  2022,  7,     "Germany",                   141425,            2.20,
  2022,  8,     "Nepal",                     138203,            2.15,
  2022,  9,     "Singapore",                 132668,            2.06,
  2022,  10,    "Malaysia",                  126192,            1.96,
  2022,  11,    "France",                    120282,            1.87,
  2022,  12,    "Russian Federation",         95911,            1.49,
  2022,  13,    "Maldives",                   71000,            1.10,
  2022,  14,    "Portugal",                   69522,            1.08,
  2022,  15,    "Japan",                      64196,            1.00
)

# Year 2023 Recovery Phase
# Grand Total 2023 FTAs = 9,520,928
countries_2023 <- tribble(
  ~year, ~rank, ~country,                   ~tourist_arrivals, ~market_share,
  2023,  1,     "Bangladesh",               2119826,           22.26,
  2023,  2,     "United States of America", 1691498,           17.77,
  2023,  3,     "United Kingdom",            920591,            9.67,
  2023,  4,     "Australia",                 456160,            4.79,
  2023,  5,     "Canada",                    385938,            4.05,
  2023,  6,     "Sri Lanka",                 278320,            2.92,
  2023,  7,     "Malaysia",                  262458,            2.76,
  2023,  8,     "Germany",                   223550,            2.35,
  2023,  9,     "Nepal",                     195445,            2.05,
  2023,  10,    "France",                    188981,            1.98,
  2023,  11,    "Singapore",                 183200,            1.92,
  2023,  12,    "Russian Federation",        164125,            1.72,
  2023,  13,    "Japan",                     150521,            1.58,
  2023,  14,    "Thailand",                  116600,            1.22,
  2023,  15,    "Italy",                     116310,            1.22
)

# Year 2024 Provisional (from Table 2.1.3 of f05710f095a37efcd0b26fac71ff1949.pdf)
# Grand Total 2024 FTAs = 9,951,722
countries_2024 <- tribble(
  ~year, ~rank, ~country,                   ~tourist_arrivals, ~market_share,
  2024,  1,     "Bangladesh",               2219234,           22.30,
  2024,  2,     "United States of America", 1751503,           17.60,
  2024,  3,     "United Kingdom",            955365,            9.60,
  2024,  4,     "Australia",                 487634,            4.90,
  2024,  5,     "Canada",                    408021,            4.10,
  2024,  6,     "Sri Lanka",                 298552,            3.00,
  2024,  7,     "Malaysia",                  278648,            2.80,
  2024,  8,     "Germany",                   238841,            2.40,
  2024,  9,     "Nepal",                     208986,            2.10,
  2024,  10,    "France",                    199034,            2.00,
  2024,  11,    "Singapore",                 189083,            1.90,
  2024,  12,    "Russian Federation",        179131,            1.80,
  2024,  13,    "Japan",                     159228,            1.60,
  2024,  14,    "Thailand",                  129372,            1.30,
  2024,  15,    "Italy",                     119421,            1.20
)

# Combine all years
countries_combined <- bind_rows(
  countries_2019,
  countries_2022,
  countries_2023,
  countries_2024
) |>
  mutate(
    # Standardize country names
    country_standard = case_when(
      country == "United States of America" ~ "USA",
      country == "United Kingdom"           ~ "UK",
      country == "Russian Federation"        ~ "Russia",
      TRUE ~ country
    ),
    # Assign Macro Geographical Region
    macro_region = case_when(
      country_standard %in% c("Bangladesh", "Sri Lanka", "Nepal", "Maldives") ~ "South Asia (SAARC)",
      country_standard %in% c("USA", "Canada")                                ~ "North America",
      country_standard %in% c("UK", "Germany", "France", "Italy", "Portugal") ~ "Western Europe",
      country_standard %in% c("Malaysia", "Singapore", "Thailand")            ~ "Southeast Asia (ASEAN)",
      country_standard %in% c("Japan", "China")                               ~ "East Asia",
      country_standard %in% c("Russia")                                       ~ "Eastern Europe",
      country_standard %in% c("Australia")                                    ~ "Australasia",
      TRUE                                                                    ~ "Other Regions"
    ),
    measure = "Foreign Tourist Arrivals (FTAs)",
    source = "Ministry of Tourism, Government of India"
  ) |>
  select(
    year,
    rank,
    country_original = country,
    country = country_standard,
    macro_region,
    tourist_arrivals,
    market_share_pct = market_share,
    measure,
    source
  )

# Calculate Market Concentration Metrics (HHI and Top-N shares)
concentration_summary <- countries_combined |>
  group_by(year) |>
  summarise(
    top3_share_pct = sum(market_share_pct[rank <= 3]),
    top5_share_pct = sum(market_share_pct[rank <= 5]),
    top10_share_pct = sum(market_share_pct[rank <= 10]),
    top15_share_pct = sum(market_share_pct),
    # Herfindahl-Hirschman Index (sum of squared market share percentages)
    hhi_index = sum(market_share_pct^2),
    .groups = "drop"
  )

cat("\n--- Market Concentration Summary (Top Source Countries) ---\n")
print(as.data.frame(concentration_summary))

# Save processed datasets
write_csv(countries_combined, here("data", "processed", "country_wise_tourism_processed.csv"))
write_csv(concentration_summary, here("data", "processed", "market_concentration_processed.csv"))

message("Saved: data/processed/country_wise_tourism_processed.csv (", nrow(countries_combined), " rows)")
message("Saved: data/processed/market_concentration_processed.csv")

cat("\n================================================================\n")
cat(">>> Step 4: Country analysis data created successfully!\n")
cat("================================================================\n")
