# ==============================================================================
# Script: 09_visualizations.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Generate publication-ready ggplot2 visualizations for inbound trends,
#          seasonality, country origins, COVID recovery, and heritage footfall.
#          Save plots in output/plots/.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(scales)
  library(viridis)
})

message(">>> Starting Step 9: Publication-Quality Data Visualizations...")

dir.create(here("output", "plots"), recursive = TRUE, showWarnings = FALSE)

# Clean, professional theme for all plots
theme_tourism <- function() {
  theme_minimal(base_size = 11) +
    theme(
      plot.title = element_text(face = "bold", size = 13, color = "#1a1a1a", margin = margin(b = 6)),
      plot.subtitle = element_text(size = 10, color = "#555555", margin = margin(b = 10)),
      plot.caption = element_text(size = 8, color = "#777777", hjust = 0, margin = margin(t = 8)),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_line(color = "#ebebeb"),
      panel.grid.major.y = element_line(color = "#ebebeb"),
      axis.title = element_text(face = "bold", size = 9, color = "#333333"),
      axis.text = element_text(color = "#444444"),
      legend.position = "bottom",
      legend.title = element_text(face = "bold", size = 9),
      plot.background = element_rect(fill = "#ffffff", color = NA)
    )
}

# ------------------------------------------------------------------------------
# 1. Monthly Tourist Arrivals Trend (2019 - 2024)
# ------------------------------------------------------------------------------
message("Plotting 01: Monthly Tourist Arrivals Trend...")
monthly_df <- read_csv(here("data", "final", "national_tourism_time_series.csv"), show_col_types = FALSE)

p1 <- ggplot(monthly_df, aes(x = date, y = tourist_arrivals)) +
  # Highlight COVID lockdown shock period
  annotate("rect",
    xmin = as.Date("2020-03-01"), xmax = as.Date("2022-03-01"),
    ymin = -Inf, ymax = Inf,
    fill = "#fed7d7", alpha = 0.5
  ) +
  annotate("text",
    x = as.Date("2021-03-01"), y = 1150000,
    label = "COVID-19 Disruption Phase\n(Flight Suspensions & Air Bubbles)",
    size = 3.2, color = "#9b2c2c", fontface = "italic"
  ) +
  geom_line(aes(y = trailing_12m_sum / 12),
            color = "#dd6b20", linewidth = 0.9, linetype = "dashed", na.rm = TRUE) +
  geom_line(color = "#1a365d", linewidth = 1.1) +
  geom_point(color = "#2b6cb0", size = 1.8) +
  geom_point(
    data = monthly_df |> filter(tourist_arrivals == min(tourist_arrivals) | date == max(date)),
    color = "#e53e3e", size = 2.5
  ) +
  geom_text(
    data = monthly_df |> filter(tourist_arrivals == min(tourist_arrivals) | date == max(date)),
    aes(label = paste0(format(date, "%b %Y"), "\n", label_comma()(tourist_arrivals))),
    vjust = -0.8, size = 2.8, color = "#4a5568", fontface = "bold"
  ) +
  scale_y_continuous(labels = label_comma(), limits = c(0, 1300000)) +
  scale_x_date(date_breaks = "6 months", date_labels = "%b %Y") +
  labs(
    title = "Foreign Tourist Arrivals (FTAs) in India: 2019 - 2024",
    subtitle = "Monthly inbound arrivals showing pre-pandemic baseline, sudden collapse, and strong multi-year recovery",
    x = "Observation Month",
    y = "Monthly Foreign Tourist Arrivals (FTAs)",
    caption = "Dashed line = trailing 12-month average. Source: Ministry of Tourism, Government of India (Compiled from Annual Statistics & Table 2.3.1)"
  ) +
  theme_tourism() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave(here("output", "plots", "01_monthly_tourist_arrivals_trend.png"), p1, width = 10, height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 2. Seasonality Profile by Month
# ------------------------------------------------------------------------------
message("Plotting 02: Monthly Seasonality Profile...")
season_df <- read_csv(here("output", "tables", "eda_monthly_seasonality.csv"), show_col_types = FALSE)

season_df <- season_df |>
  mutate(month = factor(month, levels = month))

p2 <- ggplot(season_df, aes(x = month, y = seasonality_index, fill = seasonal_category)) +
  geom_col(width = 0.65, alpha = 0.9) +
  geom_text(aes(label = paste0(round(seasonality_index, 1), "%")),
            vjust = -0.35, size = 3.1, fontface = "bold", color = "#2d3748") +
  geom_hline(yintercept = 100, linetype = "dashed", color = "#e53e3e", linewidth = 0.8) +
  annotate("text", x = 2, y = 104, label = "Baseline (100 = Average Month)", color = "#e53e3e", size = 3, fontface = "bold") +
  scale_fill_manual(
    values = c(
      "High Peak Season (Winter)" = "#2b6cb0",
      "Moderate Season (Shoulder)" = "#4299e1",
      "Low Season (Summer/Monsoon)" = "#cbd5e0"
    )
  ) +
  scale_y_continuous(labels = function(x) paste0(x, "%"), limits = c(0, 150)) +
  labs(
    title = "Inbound Tourism Seasonality Index by Month",
    subtitle = "Relative arrival intensity in normalized years (2019, 2023, 2024); Winter surge vs Summer trough",
    x = "Month",
    y = "Seasonality Index (% of Annual Monthly Mean)",
    fill = "Seasonality Tier",
    caption = "Index = (Mean Monthly Arrivals / Overall Monthly Mean) * 100. High season: Nov-Feb; Low season: May-Jun."
  ) +
  theme_tourism() +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))

ggsave(here("output", "plots", "02_seasonality_patterns_by_month.png"), p2, width = 9, height = 5.2, dpi = 300)

# ------------------------------------------------------------------------------
# 3. Post-COVID Recovery Trajectory (Annual vs 2019 Baseline)
# ------------------------------------------------------------------------------
message("Plotting 03: Post-COVID Recovery Trajectory...")
covid_df <- read_csv(here("output", "tables", "eda_annual_summary.csv"), show_col_types = FALSE)

p3 <- ggplot(covid_df, aes(x = factor(year), y = recovery_vs_2019_pct, fill = phase)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = paste0(recovery_vs_2019_pct, "%\n(", label_comma()(total_arrivals), ")")),
            vjust = -0.3, size = 3.2, fontface = "bold") +
  geom_hline(yintercept = 100, linetype = "dotted", color = "#2d3748", linewidth = 0.8) +
  annotate("text", x = 4.5, y = 106, label = "2019 baseline = 100%",
           hjust = 0.5, size = 3, color = "#2d3748", fontface = "bold") +
  scale_fill_manual(
    values = c(
      "Pre-COVID Peak" = "#2c5282",
      "Pandemic Collapse" = "#e53e3e",
      "Reopening Rebound" = "#dd6b20",
      "Sustained Recovery" = "#38a169"
    )
  ) +
  scale_y_continuous(labels = function(x) paste0(x, "%"), limits = c(0, 120)) +
  labs(
    title = "Annual Foreign Tourist Arrivals: Recovery Trajectory vs 2019 Baseline",
    subtitle = "Inbound arrivals reaching 91.05% of pre-pandemic peak by 2024 (9.95 Million FTAs)",
    x = "Calendar Year",
    y = "Recovery Level (% of 2019 Arrivals)",
    fill = "Macro Phase",
    caption = "Source: Ministry of Tourism, Government of India. 2019 Baseline = 10,930,355 FTAs."
  ) +
  theme_tourism()

ggsave(here("output", "plots", "03_covid_recovery_trajectory.png"), p3, width = 8.5, height = 5.2, dpi = 300)

# ------------------------------------------------------------------------------
# 4. Top 10 Source Countries in 2024 (Market Shares)
# ------------------------------------------------------------------------------
message("Plotting 04: Top Source Countries...")
country_df <- read_csv(here("data", "final", "country_wise_tourism.csv"), show_col_types = FALSE)

top10_2024 <- country_df |>
  filter(year == 2024, rank <= 10) |>
  arrange(tourist_arrivals) |>
  mutate(country = factor(paste0("#", rank, "  ", country),
                          levels = paste0("#", rank, "  ", country)))

p4 <- ggplot(top10_2024, aes(x = tourist_arrivals, y = country, fill = macro_region)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = paste0(label_comma()(tourist_arrivals), " (", market_share_pct, "%)")),
            hjust = -0.1, size = 3.2, fontface = "bold") +
  scale_x_continuous(labels = label_comma(), breaks = seq(0, 2500000, 500000),
                     limits = c(0, 2800000), expand = expansion(mult = c(0, 0.02))) +
  scale_fill_brewer(palette = "Set2") +
  labs(
    title = "Top 10 Source Countries for Inbound Tourism to India (2024)",
    subtitle = "Bangladesh and USA remain top origin markets, contributing nearly 40% of all inbound tourists",
    x = "Foreign Tourist Arrivals (FTAs)",
    y = "Country of Nationality",
    fill = "Geographical Region",
    caption = "Source: Ministry of Tourism Provisional Estimates 2024/2025 (Table 2.1.3)"
  ) +
  theme_tourism()

ggsave(here("output", "plots", "04_top_source_countries_2024.png"), p4, width = 9.5, height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 5. COVID Impact on Foreign Footfall at Top Monuments
# ------------------------------------------------------------------------------
message("Plotting 05: Monument Heritage Disruption...")
monument_df <- read_csv(here("output", "tables", "eda_top_monuments_impact.csv"), show_col_types = FALSE)

top8_monuments <- monument_df |>
  filter(monument_name != "Grand Total") |>
  head(7) |>
  mutate(monument_name = factor(monument_name, levels = rev(monument_name))) |>
  mutate(decline_pct = round(((foreign_2020_21 - foreign_2019_20) / foreign_2019_20) * 100, 1)) |>
  select(monument_name, foreign_2019_20, foreign_2020_21, decline_pct) |>
  pivot_longer(cols = starts_with("foreign_"), names_to = "period", values_to = "visitors") |>
  mutate(period = ifelse(period == "foreign_2019_20", "FY 2019-20 (Pre-COVID)", "FY 2020-21 (COVID Lockdown)"))

decline_labels <- top8_monuments |>
  distinct(monument_name, decline_pct) |>
  mutate(label = paste0("Decline: ", decline_pct, "%"))

p5 <- ggplot(top8_monuments, aes(x = visitors, y = monument_name, fill = period)) +
  geom_col(position = "dodge", width = 0.7) +
  geom_text(data = decline_labels,
            aes(x = 735000, y = monument_name, label = label),
            inherit.aes = FALSE, hjust = 1, size = 2.8,
            color = "#742a2a", fontface = "bold") +
  scale_x_continuous(labels = label_comma(), limits = c(0, 800000)) +
  scale_fill_manual(values = c("FY 2019-20 (Pre-COVID)" = "#2b6cb0", "FY 2020-21 (COVID Lockdown)" = "#e53e3e")) +
  labs(
    title = "Foreign Ticketed Visitors at Premier Monuments: Pre-COVID vs COVID Shock",
    subtitle = "Iconic heritage sites experienced catastrophic 98% to 99% contractions in foreign visitor traffic",
    x = "Ticketed Foreign Visitors",
    y = "Heritage Monument",
    fill = "Fiscal Year",
    caption = "Source: Archaeological Survey of India (ASI) / Ministry of Tourism Table 5.2.3"
  ) +
  theme_tourism()

ggsave(here("output", "plots", "05_monument_foreign_drop.png"), p5, width = 9, height = 5.2, dpi = 300)

# ------------------------------------------------------------------------------
# 6. Historical Quarterly Seasonality (2005 - 2016)
# ------------------------------------------------------------------------------
message("Plotting 06: Historical Quarterly Trend...")
quarterly_df <- read_csv(here("data", "final", "quarterly_tourism_historical.csv"), show_col_types = FALSE)

p6 <- ggplot(quarterly_df, aes(x = date, y = tourist_arrivals, color = quarter)) +
  geom_line(aes(group = 1), color = "#a0aec0", linewidth = 0.8) +
  geom_point(size = 2.5) +
  geom_smooth(aes(group = 1), method = "lm", formula = y ~ x, se = FALSE,
              color = "#1a365d", linetype = "dashed", linewidth = 0.8) +
  scale_color_manual(
    values = c("Q1" = "#3182ce", "Q2" = "#dd6b20", "Q3" = "#38a169", "Q4" = "#805ad5")
  ) +
  scale_y_continuous(labels = label_comma()) +
  scale_x_date(date_breaks = "2 years", date_labels = "%Y") +
  labs(
    title = "Historical Quarterly Foreign Tourist Arrivals in India (2005 - 2016)",
    subtitle = "Consistent multi-year expansion from 3.92M (2005) to 8.80M (2016) with regular Q4 winter peaks",
    x = "Year",
    y = "Quarterly Tourist Arrivals",
    color = "Quarter",
    caption = "Source: Kaggle Inbound Tourism Archive / Ministry of Tourism Quarterly Records"
  ) +
  theme_tourism()

ggsave(here("output", "plots", "06_historical_quarterly_trend.png"), p6, width = 9.5, height = 5.2, dpi = 300)

# ------------------------------------------------------------------------------
# 7. Year vs Month Inbound Arrival Heatmap
# ------------------------------------------------------------------------------
message("Plotting 07: Year vs Month Heatmap...")
month_levels <- c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")

heatmap_df <- monthly_df |>
  mutate(
    month_abb = factor(substr(month, 1, 3), levels = month_levels),
    year_factor = factor(year, levels = rev(sort(unique(year))))
  )

p7 <- ggplot(heatmap_df, aes(x = month_abb, y = year_factor, fill = tourist_arrivals)) +
  geom_tile(color = "white", linewidth = 0.5) +
  scale_fill_viridis_c(option = "magma", labels = label_comma(), name = "Arrivals",
                       guide = guide_colorbar(barheight = unit(0.45, "cm"),
                                              title.position = "top")) +
  geom_text(aes(label = paste0(round(tourist_arrivals / 1000, 0), "k")),
            color = ifelse(heatmap_df$tourist_arrivals > 500000, "white", "black"),
            size = 2.6, fontface = "bold") +
  labs(
    title = "Monthly Inbound Tourism Heatmap: 2019 - 2024",
    subtitle = "Arrival intensity across calendar months showing severe lockdown depression and rapid winter rebounds",
    x = "Month",
    y = "Year",
    caption = "Figures in thousands ('k'). Source: Ministry of Tourism, Government of India."
  ) +
  theme_tourism() +
  theme(panel.grid = element_blank())

ggsave(here("output", "plots", "07_year_vs_month_heatmap.png"), p7, width = 10, height = 5, dpi = 300)

cat("\n================================================================\n")
cat(">>> Step 9: All 7 publication-quality graphs saved to output/plots/!\n")
cat("================================================================\n")
