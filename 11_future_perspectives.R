# ============================================================================
# Script: 11_future_perspectives.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Additive Future Perspectives, Scenario Analysis, and Decision Support.
# This script reads existing final datasets and forecast outputs only.
# ============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(lubridate)
  library(scales)
})

message(">>> Starting Step 11: Future Perspectives & Prescriptive Analytics...")

dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)
dir.create(here("output", "plots"), recursive = TRUE, showWarnings = FALSE)

# Existing project outputs are treated as read-only inputs.
forecast_monthly <- read_csv(
  here("output", "tables", "inbound_tourism_forecast_2025_2026.csv"),
  show_col_types = FALSE
)
forecast_annual <- read_csv(
  here("output", "tables", "annual_projected_totals_2025_2026.csv"),
  show_col_types = FALSE
)
country_df <- read_csv(
  here("data", "final", "country_wise_tourism.csv"),
  show_col_types = FALSE
)
seasonality_df <- read_csv(
  here("output", "tables", "eda_monthly_seasonality.csv"),
  show_col_types = FALSE
)
annual_df <- read_csv(
  here("output", "tables", "eda_annual_summary.csv"),
  show_col_types = FALSE
)

# ------------------------------------------------------------------------------
# 1. Scenario analysis around the existing SARIMA point forecast
# ------------------------------------------------------------------------------
# These are transparent planning sensitivities, not replacement forecasts.
scenario_assumptions <- tribble(
  ~scenario, ~adjustment_pct, ~planning_interpretation,
  "Conservative", -15, "Demand is 15% below the existing point forecast because of connectivity, visa, or geopolitical friction.",
  "Baseline",       0, "Use the existing SARIMA point forecast without adjustment.",
  "Optimistic",    15, "Demand is 15% above the existing point forecast because of stronger connectivity, marketing, or policy support."
)

scenario_monthly <- crossing(
  forecast_monthly |> select(date, year, month, forecast_arrivals),
  scenario_assumptions
) |>
  mutate(
    scenario_arrivals = round(pmax(forecast_arrivals * (1 + adjustment_pct / 100), 0), 0),
    source = "Existing SARIMA forecast with transparent planning sensitivity"
  ) |>
  select(date, year, month, scenario, adjustment_pct, forecast_arrivals,
         scenario_arrivals, planning_interpretation, source)

scenario_annual <- scenario_monthly |>
  group_by(year, scenario, adjustment_pct, planning_interpretation, source) |>
  summarise(
    projected_arrivals = sum(scenario_arrivals),
    .groups = "drop"
  ) |>
  left_join(
    forecast_annual |> select(year, baseline_forecast = projected_annual_fta),
    by = "year"
  ) |>
  mutate(
    difference_vs_baseline = projected_arrivals - baseline_forecast,
    recovery_vs_2019_pct = round(projected_arrivals / 10930355 * 100, 2)
  ) |>
  arrange(year, factor(scenario, levels = c("Conservative", "Baseline", "Optimistic")))

write_csv(scenario_monthly, here("output", "tables", "future_scenarios_monthly.csv"))
write_csv(scenario_annual, here("output", "tables", "future_scenarios_annual.csv"))

# Scenario visualization: annual planning range around the existing forecast.
p_scenario <- ggplot(scenario_annual,
                     aes(x = factor(year), y = projected_arrivals,
                         fill = scenario)) +
  geom_col(position = position_dodge(width = 0.72), width = 0.62) +
  geom_text(aes(label = paste0(round(projected_arrivals / 1000000, 2), "M")),
            position = position_dodge(width = 0.72), vjust = -0.35,
            size = 3.2, fontface = "bold") +
  scale_fill_manual(values = c(
    "Conservative" = "#c05621",
    "Baseline" = "#2b6cb0",
    "Optimistic" = "#2f855a"
  )) +
  scale_y_continuous(labels = label_number(scale = 1e-6, suffix = "M"),
                     expand = expansion(mult = c(0, 0.12))) +
  labs(
    title = "Future Inbound Tourism Scenarios: 2025-2026",
    subtitle = "Planning sensitivities applied to the existing SARIMA point forecast; they are not replacement model forecasts",
    x = "Projection Year",
    y = "Projected Foreign Tourist Arrivals",
    fill = "Planning Scenario",
    caption = "Scenario sensitivities: -15% / 0% / +15% relative to the existing forecast output."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "#555555"),
    plot.caption = element_text(size = 8, color = "#777777", hjust = 0),
    panel.grid.minor = element_blank(),
    legend.position = "bottom"
  )

ggsave(here("output", "plots", "10_future_scenarios_2025_2026.png"),
       p_scenario, width = 9, height = 5.5, dpi = 300)

# ------------------------------------------------------------------------------
# 2. Source-market prioritization for future marketing and partnerships
# ------------------------------------------------------------------------------
# Priority combines current scale, recent recovery, and observed persistence.
# It is a transparent screening index, not a causal demand model.
min_max <- function(values) {
  spread <- max(values, na.rm = TRUE) - min(values, na.rm = TRUE)
  if (spread == 0) return(rep(1, length(values)))
  (values - min(values, na.rm = TRUE)) / spread
}

market_summary <- country_df |>
  filter(year %in% c(2022, 2023, 2024)) |>
  group_by(country, macro_region) |>
  summarise(
    latest_arrivals = tourist_arrivals[year == 2024][1],
    latest_share_pct = market_share_pct[year == 2024][1],
    arrivals_2022 = tourist_arrivals[year == 2022][1],
    arrivals_2023 = tourist_arrivals[year == 2023][1],
    arrivals_2024 = tourist_arrivals[year == 2024][1],
    years_observed = n_distinct(year),
    .groups = "drop"
  ) |>
  filter(!is.na(latest_arrivals)) |>
  mutate(
    growth_reference_year = if_else(!is.na(arrivals_2022), 2022L, 2023L),
    growth_reference_arrivals = if_else(!is.na(arrivals_2022), arrivals_2022, arrivals_2023),
    growth_2022_2024_pct = round((arrivals_2024 / growth_reference_arrivals - 1) * 100, 2),
    scale_score = min_max(latest_share_pct),
    growth_score = min_max(growth_2022_2024_pct),
    persistence_score = years_observed / 3,
    priority_score = round(100 * (0.50 * scale_score +
                                  0.30 * growth_score +
                                  0.20 * persistence_score), 1),
    priority_tier = case_when(
      priority_score >= 65 ~ "Priority 1: defend and expand",
      priority_score >= 40 ~ "Priority 2: grow selectively",
      TRUE ~ "Priority 3: diversify and test"
    ),
    recommended_action = case_when(
      priority_tier == "Priority 1: defend and expand" ~
        "Protect connectivity and conversion; use tailored campaigns and capacity planning.",
      priority_tier == "Priority 2: grow selectively" ~
        "Test focused campaigns, partnerships, and route support before scaling.",
      TRUE ~
        "Use diversification pilots and monitor response before committing major resources."
    )
  ) |>
  arrange(desc(priority_score), desc(latest_arrivals))

write_csv(market_summary, here("output", "tables", "future_source_market_prioritization.csv"))

p_market <- market_summary |>
  slice_max(priority_score, n = 10, with_ties = FALSE) |>
  mutate(country = forcats::fct_reorder(country, priority_score)) |>
  ggplot(aes(x = priority_score, y = country, fill = priority_tier)) +
  geom_col(width = 0.65) +
  geom_text(aes(label = paste0(priority_score, " | ", latest_share_pct, "% share")),
            hjust = -0.08, size = 3, fontface = "bold") +
  scale_x_continuous(limits = c(0, 110), breaks = seq(0, 100, 20),
                     expand = expansion(mult = c(0, 0.02))) +
  scale_fill_manual(values = c(
    "Priority 1: defend and expand" = "#2b6cb0",
    "Priority 2: grow selectively" = "#dd6b20",
    "Priority 3: diversify and test" = "#718096"
  )) +
  labs(
    title = "Source-Market Prioritization for Future Action",
    subtitle = "Transparent screening index combining 2024 scale, 2022-2024 recovery, and observed persistence",
    x = "Planning Priority Score (0-100)",
    y = "Source Market",
    fill = "Recommended Portfolio Role",
    caption = "Weights: current market share 50%, recent growth 30%, persistence across 2022-2024 20%."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 13),
    plot.subtitle = element_text(color = "#555555"),
    plot.caption = element_text(size = 8, color = "#777777", hjust = 0),
    panel.grid.minor = element_blank(),
    legend.position = "bottom"
  )

ggsave(here("output", "plots", "11_source_market_prioritization.png"),
       p_market, width = 10, height = 6, dpi = 300)

# ------------------------------------------------------------------------------
# 3. Seasonal operating calendar for capacity and marketing decisions
# ------------------------------------------------------------------------------
forecast_seasonality <- forecast_monthly |>
  group_by(month) |>
  summarise(
    avg_forecast_arrivals = round(mean(forecast_arrivals), 0),
    .groups = "drop"
  )

operating_calendar <- seasonality_df |>
  select(month_num, month, seasonality_index, seasonal_category) |>
  left_join(forecast_seasonality, by = "month") |>
  mutate(
    operating_priority = case_when(
      seasonal_category == "High Peak Season (Winter)" ~ "Protect capacity and yield; confirm staffing and transport early.",
      seasonal_category == "Moderate Season (Shoulder)" ~ "Maintain flexible inventory; target events, business travel, and conversion campaigns.",
      TRUE ~ "Use tactical promotions, maintenance windows, and domestic or regional demand offsets."
    ),
    decision_owner = case_when(
      seasonal_category == "High Peak Season (Winter)" ~ "Hotels, airlines, tourism boards",
      seasonal_category == "Moderate Season (Shoulder)" ~ "Hotels, destination managers, marketers",
      TRUE ~ "Hotels, tourism boards, heritage operators"
    )
  ) |>
  arrange(month_num)

write_csv(operating_calendar, here("output", "tables", "future_seasonal_operating_calendar.csv"))

# ------------------------------------------------------------------------------
# 4. Compact outlook summary for the new documentation layer
# ------------------------------------------------------------------------------
outlook_summary <- tibble(
  metric = c(
    "Existing SARIMA baseline 2025",
    "Existing SARIMA baseline 2026",
    "Conservative planning case adjustment",
    "Optimistic planning case adjustment",
    "2024 top-two source-market share",
    "Peak seasonal month by index"
  ),
  value = c(
    format(scenario_annual |> filter(year == 2025, scenario == "Baseline") |> pull(projected_arrivals), big.mark = ","),
    format(scenario_annual |> filter(year == 2026, scenario == "Baseline") |> pull(projected_arrivals), big.mark = ","),
    "-15%",
    "+15%",
    paste0(round(sum(country_df |> filter(year == 2024, rank <= 2) |> pull(market_share_pct)), 1), "%"),
    seasonality_df |> slice_max(seasonality_index, n = 1, with_ties = FALSE) |> pull(month)
  ),
  interpretation = c(
    "Use as the central planning reference, not a guarantee.",
    "Use as the central planning reference, not a guarantee.",
    "Stress test for demand or connectivity pressure.",
    "Upside capacity and campaign stress test.",
    "Concentration supports diversification alongside retention.",
    "Reserve inventory, staffing, and transport capacity early."
  )
)

write_csv(outlook_summary, here("output", "tables", "future_perspectives_outlook_summary.csv"))

message(">>> Step 11 completed: Future scenario, market-priority, and operating-calendar artifacts created.")

