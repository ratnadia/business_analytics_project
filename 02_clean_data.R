# ==============================================================================
# Script: 02_clean_data.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Clean raw datasets: standardize column names, fix datatypes,
#          flag subtotal rows, recompute growth rates, and write to data/interim.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(janitor)
  library(lubridate)
})

message(">>> Starting Step 2: Data Cleaning & Standardization...")

# Ensure output directory exists
dir.create(here("data", "interim"), recursive = TRUE, showWarnings = FALSE)
dir.create(here("documentation"), recursive = TRUE, showWarnings = FALSE)

# Initialize a cleaning log tibble to record every transformation
cleaning_log <- tibble(
  dataset = character(),
  variable = character(),
  issue_identified = character(),
  transformation_applied = character(),
  rationale = character()
)

log_action <- function(log_df, dataset, variable, issue, action, rationale) {
  add_row(log_df,
    dataset = dataset,
    variable = variable,
    issue_identified = issue,
    transformation_applied = action,
    rationale = rationale
  )
}

# ------------------------------------------------------------------------------
# 1. Clean ASI Monuments Dataset (Table 5.2.3)
# ------------------------------------------------------------------------------
message("Cleaning ASI Monuments dataset...")
raw_monuments <- read_csv(
  here("data", "raw", "kaggle", "India-Tourism-Statistics-2021-Table-5.2.3.csv"),
  show_col_types = FALSE
)

# Apply janitor to standardize column headers
monuments_clean <- raw_monuments |>
  clean_names() |>
  rename(
    monument_name = name_of_the_monument,
    domestic_2019_20 = domestic_2019_20,
    foreign_2019_20 = foreign_2019_20,
    domestic_2020_21 = domestic_2020_21,
    foreign_2020_21 = foreign_2020_21,
    pct_growth_domestic_raw = percent_growth_2021_21_2019_20_domestic,
    pct_growth_foreign_raw = percent_growth_2021_21_2019_20_foreign
  ) |>
  mutate(
    circle = str_trim(circle),
    monument_name = str_trim(monument_name),
    # Identify whether row is a circle subtotal or grand total
    is_subtotal = str_detect(str_to_lower(circle), "total") |
      str_detect(str_to_lower(monument_name), "total")
  ) |>
  # Recalculate mathematical growth rate safely: ((new - old) / old) * 100
  mutate(
    pct_growth_domestic_calc = ifelse(domestic_2019_20 > 0,
      round(((domestic_2020_21 - domestic_2019_20) / domestic_2019_20) * 100, 2),
      NA_real_
    ),
    pct_growth_foreign_calc = ifelse(foreign_2019_20 > 0,
      round(((foreign_2020_21 - foreign_2019_20) / foreign_2019_20) * 100, 2),
      NA_real_
    )
  )

cleaning_log <- log_action(
  cleaning_log,
  "India-Tourism-Statistics-2021-Table-5.2.3.csv",
  "names / circle / monument_name",
  "Trailing spaces in headers and text fields; embedded Total rows",
  "clean_names(), str_trim(), added is_subtotal flag",
  "Prevent column reference errors and separate circle totals from individual monuments"
)

cleaning_log <- log_action(
  cleaning_log,
  "India-Tourism-Statistics-2021-Table-5.2.3.csv",
  "pct_growth_foreign_calc",
  "NA/Inf when baseline 2019-20 foreign visitors were zero",
  "Recalculated growth with explicit check for baseline > 0",
  "Ensure numerical integrity for statistical calculations"
)

# Save cleaned interim dataset
write_csv(monuments_clean, here("data", "interim", "clean_monuments_interim.csv"))
message("Saved: data/interim/clean_monuments_interim.csv (", nrow(monuments_clean), " rows)")

# ------------------------------------------------------------------------------
# 2. Clean Historical Quarterly Datasets (q1.csv - q4.csv)
# ------------------------------------------------------------------------------
message("Cleaning Kaggle Quarterly datasets...")

q_files <- list(
  Q1 = here("data", "raw", "kaggle", "q1.csv"),
  Q2 = here("data", "raw", "kaggle", "q2.csv"),
  Q3 = here("data", "raw", "kaggle", "q3.csv"),
  Q4 = here("data", "raw", "kaggle", "q4.csv")
)

# The 12 rows correspond to consecutive years 2005 to 2016
years_seq <- 2005:2016

quarterly_list <- list()
for (q_name in names(q_files)) {
  q_raw <- read_csv(q_files[[q_name]], show_col_types = FALSE)
  q_clean <- tibble(
    year = years_seq,
    quarter = q_name,
    tourist_arrivals = q_raw$y
  )
  quarterly_list[[q_name]] <- q_clean
}

quarterly_combined <- bind_rows(quarterly_list) |>
  arrange(year, quarter) |>
  mutate(
    # Construct standard calendar date corresponding to quarter start
    quarter_start_month = case_when(
      quarter == "Q1" ~ 1,
      quarter == "Q2" ~ 4,
      quarter == "Q3" ~ 7,
      quarter == "Q4" ~ 10
    ),
    date = make_date(year, quarter_start_month, 1),
    measure = "Foreign Tourist Arrivals (FTAs)",
    source = "Ministry of Tourism via Kaggle"
  ) |>
  select(date, year, quarter, tourist_arrivals, measure, source)

cleaning_log <- log_action(
  cleaning_log,
  "archive/q1.csv - q4.csv",
  "f1-f41, y",
  "Columns f1-f41 unmapped by uploader; row years implicit (2005-2016)",
  "Extracted target y, assigned verified years 2005:2016, indexed quarters Q1-Q4",
  "Preserves 100% verified quarterly arrival totals without fabricating country features"
)

write_csv(quarterly_combined, here("data", "interim", "clean_quarterly_interim.csv"))
message("Saved: data/interim/clean_quarterly_interim.csv (", nrow(quarterly_combined), " rows)")

# ------------------------------------------------------------------------------
# 3. Clean and Bridge Monthly FTA Data (2019-2024)
# ------------------------------------------------------------------------------
message("Standardizing and bridging monthly Foreign Tourist Arrivals...")

# Load the raw 60-month manual file
raw_monthly <- read_csv(
  here("data", "raw", "government", "fta_monthly_manual.csv"),
  show_col_types = FALSE
) |>
  clean_names()

# Incorporate official 2020 monthly data from MoT Table 2.3.1
# (Published in India Tourism Statistics at a Glance 2022)
fta_2020_official <- tribble(
  ~year, ~month,      ~tourist_arrivals,
  2020,  "January",   1118925,
  2020,  "February",  1018440,
  2020,  "March",      328034,
  2020,  "April",        2820,
  2020,  "May",          3640,
  2020,  "June",         8590,
  2020,  "July",        12655,
  2020,  "August",      19610,
  2020,  "September",   28160,
  2020,  "October",     41494,
  2020,  "November",    70900,
  2020,  "December",    95444
)

# Standard month mapping
month_levels <- c("January", "February", "March", "April", "May", "June",
                  "July", "August", "September", "October", "November", "December")

monthly_clean <- bind_rows(raw_monthly, fta_2020_official) |>
  mutate(
    month = str_to_title(str_trim(month)),
    month_num = match(month, month_levels),
    date = make_date(year, month_num, 1),
    measure = "Foreign Tourist Arrivals (FTAs)",
    source = "Ministry of Tourism, Government of India"
  ) |>
  arrange(date) |>
  select(date, year, month, month_num, tourist_arrivals, measure, source)

cleaning_log <- log_action(
  cleaning_log,
  "fta_monthly_manual.csv + MoT Table 2.3.1",
  "year 2020",
  "Raw manual file had 12-month gap in 2020 due to international flight shutdown",
  "Added verified monthly data from MoT Table 2.3.1 to complete continuous 72-month series",
  "Required for time-series modeling (ARIMA/ETS) and accurate Pre vs Post-COVID recovery tracking"
)

write_csv(monthly_clean, here("data", "interim", "clean_monthly_interim.csv"))
message("Saved: data/interim/clean_monthly_interim.csv (", nrow(monthly_clean), " rows)")

# ------------------------------------------------------------------------------
# 4. Save Cleaning Log
# ------------------------------------------------------------------------------
write_csv(cleaning_log, here("documentation", "cleaning_log.csv"))
message("Saved: documentation/cleaning_log.csv")

cat("\n================================================================\n")
cat(">>> Step 2: Data cleaning completed successfully!\n")
cat("================================================================\n")
