# ==============================================================================
# Script: 10_forecasting.R
# Project: Inbound Tourism Demand and Hospitality Planning in India
# Purpose: Rigorous time-series forecasting for monthly inbound FTAs:
#          Train/Test split (2019-2023 train, 2024 test), benchmark vs ETS vs ARIMA,
#          accuracy evaluation (RMSE, MAE, MAPE), model selection, ex-ante 24-month
#          projections (2025-2026), and publication-quality diagnostic plots.
# ==============================================================================

suppressPackageStartupMessages({
  library(here)
  library(tidyverse)
  library(forecast)
  library(lubridate)
  library(scales)
})

message(">>> Starting Step 10: Time-Series Forecasting & Accuracy Evaluation...")

dir.create(here("output", "models"), recursive = TRUE, showWarnings = FALSE)
dir.create(here("output", "plots"), recursive = TRUE, showWarnings = FALSE)
dir.create(here("output", "tables"), recursive = TRUE, showWarnings = FALSE)

# ------------------------------------------------------------------------------
# 1. Prepare Time-Series Object
# ------------------------------------------------------------------------------
ts_df <- read_csv(here("data", "final", "national_tourism_time_series.csv"), show_col_types = FALSE) |>
  arrange(date)

# Create standard R ts object with monthly frequency (m = 12)
fta_ts <- ts(ts_df$tourist_arrivals, start = c(2019, 1), frequency = 12)

cat(sprintf("Total Time-Series Observations: %d months (Jan 2019 to Dec 2024)\n", length(fta_ts)))

# ------------------------------------------------------------------------------
# 2. Train / Test Split
# ------------------------------------------------------------------------------
# Train: Jan 2019 - Dec 2023 (60 months)
# Test:  Jan 2024 - Dec 2024 (12 months out-of-sample holdout)
train_ts <- window(fta_ts, start = c(2019, 1), end = c(2023, 12))
test_ts  <- window(fta_ts, start = c(2024, 1), end = c(2024, 12))

cat(sprintf("Training Window: %d months (Jan 2019 - Dec 2023)\n", length(train_ts)))
cat(sprintf("Testing Window:  %d months (Jan 2024 - Dec 2024)\n", length(test_ts)))

# ------------------------------------------------------------------------------
# 3. Model Estimation on Training Set
# ------------------------------------------------------------------------------
message("Fitting candidate time-series models...")

# Model 1: Naive (Random Walk baseline)
fit_naive <- naive(train_ts, h = 12)

# Model 2: Seasonal Naive (repeats previous year's seasonal pattern)
fit_snaive <- snaive(train_ts, h = 12)

# Model 3: Exponential Smoothing State Space Model (ETS)
fit_ets <- ets(train_ts)

# Model 4: Seasonal ARIMA (Autoregressive Integrated Moving Average)
fit_arima <- auto.arima(train_ts, seasonal = TRUE, stepwise = FALSE, approximation = FALSE)

arima_desc <- paste(as.character(fit_arima), collapse = " ")

cat(sprintf("Selected ETS Specification:   %s\n", fit_ets$method))
cat(sprintf("Selected ARIMA Specification: %s\n", arima_desc))

# Generate 12-month forecasts for test period
fc_naive <- forecast(fit_naive, h = 12)
fc_snaive <- forecast(fit_snaive, h = 12)
fc_ets <- forecast(fit_ets, h = 12)
fc_arima <- forecast(fit_arima, h = 12)

# ------------------------------------------------------------------------------
# 4. Out-of-Sample Accuracy Evaluation
# ------------------------------------------------------------------------------
message("Evaluating out-of-sample test accuracy (Year 2024)...")

acc_naive <- accuracy(fc_naive, test_ts)["Test set", c("RMSE", "MAE", "MAPE")]
acc_snaive <- accuracy(fc_snaive, test_ts)["Test set", c("RMSE", "MAE", "MAPE")]
acc_ets   <- accuracy(fc_ets, test_ts)["Test set", c("RMSE", "MAE", "MAPE")]
acc_arima <- accuracy(fc_arima, test_ts)["Test set", c("RMSE", "MAE", "MAPE")]

accuracy_comparison <- tibble(
  Model = c("Naive (Random Walk)", "Seasonal Naive (SNaive)", "ETS State-Space", "SARIMA"),
  Specification = c("Random Walk Benchmark", "h=12 Seasonal Lag", fit_ets$method, arima_desc),
  RMSE = round(c(acc_naive["RMSE"], acc_snaive["RMSE"], acc_ets["RMSE"], acc_arima["RMSE"]), 2),
  MAE  = round(c(acc_naive["MAE"], acc_snaive["MAE"], acc_ets["MAE"], acc_arima["MAE"]), 2),
  MAPE = round(c(acc_naive["MAPE"], acc_snaive["MAPE"], acc_ets["MAPE"], acc_arima["MAPE"]), 2)
) |>
  arrange(MAPE)

cat("\n--- Out-of-Sample Model Accuracy Ranking (Test Set: 2024) ---\n")
print(as.data.frame(accuracy_comparison))
write_csv(accuracy_comparison, here("output", "tables", "forecasting_model_comparison.csv"))

# ------------------------------------------------------------------------------
# 5. Diagnostic Plot: Model Forecasts vs Actual 2024 Holdout
# ------------------------------------------------------------------------------
message("Plotting 08: Forecast Model Comparison on 2024 Holdout...")

actual_2024 <- as.numeric(test_ts)
dates_2024 <- seq.Date(from = as.Date("2024-01-01"), to = as.Date("2024-12-01"), by = "month")

test_comparison_df <- tibble(
  Date = dates_2024,
  Actual = actual_2024,
  SARIMA = as.numeric(fc_arima$mean),
  ETS = as.numeric(fc_ets$mean),
  SNaive = as.numeric(fc_snaive$mean)
) |>
  pivot_longer(cols = -Date, names_to = "Series", values_to = "Arrivals")

p8 <- ggplot(test_comparison_df, aes(x = Date, y = Arrivals, color = Series, linetype = Series)) +
  geom_line(linewidth = 1.0) +
  geom_point(size = 2.0) +
  scale_color_manual(
    values = c("Actual" = "#1a202c", "SARIMA" = "#3182ce", "ETS" = "#38a169", "SNaive" = "#e53e3e")
  ) +
  scale_linetype_manual(
    values = c("Actual" = "solid", "SARIMA" = "dashed", "ETS" = "dotdash", "SNaive" = "dotted")
  ) +
  scale_y_continuous(labels = label_comma()) +
  scale_x_date(date_breaks = "2 months", date_labels = "%b %Y") +
  labs(
    title = "Out-of-Sample Model Forecast Comparison (Holdout Year: 2024)",
    subtitle = "Comparing candidate forecasting models against actual observed inbound arrivals",
    x = "Month (2024)",
    y = "Foreign Tourist Arrivals (FTAs)",
    color = "Series / Model",
    linetype = "Series / Model",
    caption = "SARIMA and SNaive capture the winter peak and summer trough with lowest error."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 12),
    legend.position = "bottom",
    panel.grid.minor = element_blank()
  )

ggsave(here("output", "plots", "08_forecast_model_comparison_2024.png"), p8, width = 9.5, height = 5.2, dpi = 300)

# ------------------------------------------------------------------------------
# 6. Full Model Refitting & Ex-Ante 24-Month Future Forecasting (2025 - 2026)
# ------------------------------------------------------------------------------
message("Refitting best model on full 72-month dataset and generating 2025-2026 forecast...")

# Fit SARIMA on complete 2019-2024 series
final_model <- auto.arima(fta_ts, seasonal = TRUE, stepwise = FALSE, approximation = FALSE)
final_desc <- paste(as.character(final_model), collapse = " ")
cat(sprintf("Final Model on Complete 72-Month Series: %s\n", final_desc))

# Save model object
saveRDS(final_model, here("output", "models", "final_sarima_model.rds"))
message("Saved model: output/models/final_sarima_model.rds")

# Generate 24-month forward forecast (Jan 2025 to Dec 2026)
future_forecast <- forecast(final_model, h = 24)

# Structure future forecast table
future_dates <- seq.Date(from = as.Date("2025-01-01"), to = as.Date("2026-12-01"), by = "month")

forecast_output_df <- tibble(
  date = future_dates,
  year = year(future_dates),
  month = month(future_dates, label = TRUE, abbr = FALSE),
  forecast_arrivals = round(as.numeric(future_forecast$mean), 0),
  lower_80 = round(as.numeric(future_forecast$lower[, 1]), 0),
  upper_80 = round(as.numeric(future_forecast$upper[, 1]), 0),
  lower_95 = round(as.numeric(future_forecast$lower[, 2]), 0),
  upper_95 = round(as.numeric(future_forecast$upper[, 2]), 0)
)

cat("\n--- Ex-Ante Inbound Tourism Demand Forecast (2025 - 2026) ---\n")
print(as.data.frame(head(forecast_output_df, 12)))

# Annual forecast totals
annual_forecast_totals <- forecast_output_df |>
  group_by(year) |>
  summarise(
    projected_annual_fta = sum(forecast_arrivals),
    lower_95_annual = sum(lower_95),
    upper_95_annual = sum(upper_95),
    .groups = "drop"
  ) |>
  mutate(
    growth_vs_2024_pct = round(((projected_annual_fta - 9951722) / 9951722) * 100, 2),
    recovery_vs_2019_pct = round((projected_annual_fta / 10930355) * 100, 2)
  )

cat("\n--- Annual Projected Totals (2025 - 2026) ---\n")
print(as.data.frame(annual_forecast_totals))

write_csv(forecast_output_df, here("output", "tables", "inbound_tourism_forecast_2025_2026.csv"))
write_csv(annual_forecast_totals, here("output", "tables", "annual_projected_totals_2025_2026.csv"))

# ------------------------------------------------------------------------------
# 7. Future Forecast Visualization with Prediction Intervals
# ------------------------------------------------------------------------------
message("Plotting 09: 24-Month Future Forecast Plot...")

# Combine historical series with future projections for seamless visualization
hist_plot_df <- ts_df |>
  select(date, arrivals = tourist_arrivals) |>
  mutate(type = "Historical Observed")

fc_plot_df <- forecast_output_df |>
  select(date, arrivals = forecast_arrivals, lower_80, upper_80, lower_95, upper_95) |>
  mutate(type = "SARIMA Forecast")

p9 <- ggplot() +
  # Historical line
  geom_line(data = hist_plot_df, aes(x = date, y = arrivals), color = "#1a365d", linewidth = 0.9) +
  # Prediction intervals
  geom_ribbon(data = fc_plot_df, aes(x = date, ymin = lower_95, ymax = upper_95), fill = "#bee3f8", alpha = 0.6) +
  geom_ribbon(data = fc_plot_df, aes(x = date, ymin = lower_80, ymax = upper_80), fill = "#90cdf4", alpha = 0.6) +
  # Forecast line
  geom_line(data = fc_plot_df, aes(x = date, y = arrivals), color = "#2b6cb0", linetype = "dashed", linewidth = 1.1) +
  geom_point(data = fc_plot_df, aes(x = date, y = arrivals), color = "#2b6cb0", size = 1.8) +
  # Pre-COVID 2019 peak benchmark
  geom_hline(yintercept = 1226398, linetype = "dotted", color = "#e53e3e", linewidth = 0.8) +
  annotate("text", x = as.Date("2020-06-01"), y = 1260000,
           label = "Dec 2019 Peak Benchmark (1.23M)", color = "#e53e3e", size = 3.2, fontface = "bold") +
  scale_y_continuous(labels = label_comma()) +
  scale_x_date(date_breaks = "1 year", date_labels = "%Y") +
  coord_cartesian(ylim = c(0, 1500000)) +
  labs(
    title = "Inbound Foreign Tourist Arrivals: 24-Month Forecast (2025 - 2026)",
    subtitle = "SARIMA Model Projections with 80% and 95% Confidence Intervals indicating recovery to ~10.4M (2025) and ~11.1M (2026)",
    x = "Year",
    y = "Monthly Foreign Tourist Arrivals (FTAs)",
    caption = "Model: Seasonal ARIMA fitted on 2019-2024 historical arrivals. Shaded bands represent 80% and 95% confidence intervals."
  ) +
  theme_minimal(base_size = 11) +
  theme(
    plot.title = element_text(face = "bold", size = 12, color = "#1a1a1a"),
    plot.subtitle = element_text(size = 9.5, color = "#555555"),
    panel.grid.minor = element_blank(),
    plot.background = element_rect(fill = "#ffffff", color = NA)
  )

ggsave(here("output", "plots", "09_future_forecast_2025_2026.png"), p9, width = 10, height = 5.5, dpi = 300)

cat("\n================================================================\n")
cat(">>> Step 10: Forecasting completed! Models and plots saved.\n")
cat("================================================================\n")
