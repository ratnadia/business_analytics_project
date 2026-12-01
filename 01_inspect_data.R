# ==============================================================================
# Script: 01_inspect_data.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Load raw structured datasets, inspect schemas, check missing values,
#          verify duplicates, and audit data types.
# ==============================================================================

# Step 1: Load required libraries
# 'here' provides robust relative paths starting from the project root.
# 'tidyverse' provides data manipulation tools (dplyr, readr, purrr, tibble).
suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(janitor)
})

message(">>> Starting Step 1: Data Inspection...")

# Define file paths safely using here()
path_q1 <- here("data", "raw", "kaggle", "q1.csv")
path_q2 <- here("data", "raw", "kaggle", "q2.csv")
path_q3 <- here("data", "raw", "kaggle", "q3.csv")
path_q4 <- here("data", "raw", "kaggle", "q4.csv")
path_monuments <- here("data", "raw", "kaggle", "India-Tourism-Statistics-2021-Table-5.2.3.csv")
path_monthly <- here("data", "raw", "government", "fta_monthly_manual.csv")

# Helper function to inspect a dataset
inspect_dataset <- function(file_path, dataset_name) {
  cat("\n================================================================\n")
  cat("DATASET:", dataset_name, "\n")
  cat("PATH:   ", file_path, "\n")
  cat("================================================================\n")
  
  if (!file.exists(file_path)) {
    cat("ERROR: File does not exist at path specified!\n")
    return(NULL)
  }
  
  # Read dataset
  df <- read_csv(file_path, show_col_types = FALSE)
  
  # 1. Dimensions
  cat(sprintf("Dimensions: %d Rows x %d Columns\n", nrow(df), ncol(df)))
  
  # 2. Column names & Data Types
  cat("\nColumn Summary:\n")
  col_summary <- tibble(
    Column_Name = names(df),
    Data_Type = sapply(df, class),
    Missing_Count = sapply(df, function(x) sum(is.na(x))),
    Missing_Pct = round(sapply(df, function(x) mean(is.na(x)) * 100), 2)
  )
  print(as.data.frame(head(col_summary, 12)))
  if (nrow(col_summary) > 12) {
    cat(sprintf("... and %d more columns.\n", nrow(col_summary) - 12))
  }
  
  # 3. Duplicate rows check
  n_dupes <- sum(duplicated(df))
  cat(sprintf("\nDuplicate Rows: %d\n", n_dupes))
  
  # 4. Preview first few rows
  cat("\nFirst 3 Records:\n")
  print(head(df, 3))
  
  return(invisible(df))
}

# Inspect all structured datasets
q1_data        <- inspect_dataset(path_q1, "Kaggle Quarterly Q1 (2005-2016)")
q2_data        <- inspect_dataset(path_q2, "Kaggle Quarterly Q2 (2005-2016)")
q3_data        <- inspect_dataset(path_q3, "Kaggle Quarterly Q3 (2005-2016)")
q4_data        <- inspect_dataset(path_q4, "Kaggle Quarterly Q4 (2005-2016)")
monument_data  <- inspect_dataset(path_monuments, "ASI Centrally Protected Monuments (Table 5.2.3)")
monthly_data   <- inspect_dataset(path_monthly, "Monthly Foreign Tourist Arrivals (Manual)")

cat("\n================================================================\n")
cat(">>> Inspection completed successfully for all 6 raw structured files!\n")
cat("================================================================\n")
