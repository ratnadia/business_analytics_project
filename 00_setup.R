# 00_setup.R
# Project: Inbound Tourism Demand and Hospitality Planning in India

required_packages <- c(
  "tidyverse",
  "lubridate",
  "janitor",
  "readxl",
  "readr",
  "jsonlite",
  "httr2",
  "rvest",
  "forecast",
  "fable",
  "tsibble",
  "feasts",
  "scales",
  "patchwork",
  "GGally",
  "broom",
  "glue",
  "here",
  "writexl"
)

installed_packages <- rownames(installed.packages())

missing_packages <- setdiff(
  required_packages,
  installed_packages
)

if (length(missing_packages) > 0) {
  install.packages(missing_packages)
}

invisible(
  lapply(required_packages, library, character.only = TRUE)
)

project_directories <- c(
  "data/raw",
  "data/interim",
  "data/processed",
  "data/metadata",
  "scripts",
  "models",
  "output/plots",
  "output/tables",
  "output/models",
  "documentation",
  "tests"
)

for (directory in project_directories) {
  dir.create(
    here(directory),
    recursive = TRUE,
    showWarnings = FALSE
  )
}

options(
  scipen = 999,
  stringsAsFactors = FALSE
)

message("Project setup completed successfully.")
message("Working directory: ", here())
list.files(recursive = TRUE)
dir.create("data/metadata", recursive = TRUE, showWarnings = FALSE)
headers <- c(
  "source_id",
  "source_name",
  "organization",
  "official_url",
  "download_date",
  "file_name",
  "time_period",
  "geographic_scope",
  "variables",
  "format",
  "primary_use",
  "notes"
)

data_source_log <- as.data.frame(
  matrix(ncol = length(headers), nrow = 0)
)

names(data_source_log) <- headers

write.csv(
  data_source_log,
  "data/metadata/data_source_log.csv",
  row.names = FALSE
)

cat("data_source_log.csv created successfully!")
# Create metadata folder if it doesn't exist
dir.create("data/metadata", recursive = TRUE, showWarnings = FALSE)

# Define column headers
headers <- c(
  "dataset_name",
  "variable_name",
  "definition",
  "unit",
  "data_type",
  "granularity",
  "source",
  "cleaning_rule"
)

# Create an empty data frame
data_dictionary <- as.data.frame(
  matrix(ncol = length(headers), nrow = 0)
)

# Add column names
names(data_dictionary) <- headers

# Save as CSV
write.csv(
  data_dictionary,
  "data/metadata/data_dictionary.csv",
  row.names = FALSE
)

cat("data_dictionary.csv created successfully!")
# Create documentation folder if it doesn't exist
dir.create("documentation", recursive = TRUE, showWarnings = FALSE)

# Define column headers
headers <- c(
  "dataset_name",
  "variable_name",
  "issue",
  "decision",
  "reason"
)

# Create an empty data frame
cleaning_log <- as.data.frame(
  matrix(ncol = length(headers), nrow = 0)
)

# Add column names
names(cleaning_log) <- headers

# Save as CSV
write.csv(
  cleaning_log,
  "documentation/cleaning_log.csv",
  row.names = FALSE
)

cat("cleaning_log.csv created successfully!")

