# FUTURE PERSPECTIVES, PRESCRIPTIVE ANALYTICS & DECISION SUPPORT

**Project:** Inbound Tourism Demand and Hospitality Planning in India  
**Layer:** Additive extension above the completed descriptive, diagnostic, and predictive analysis  
**Implementation:** `scripts/11_future_perspectives.R`

## 1. Scope and protection boundary

This layer does not alter the existing analysis. It reads the existing final datasets, EDA tables, and SARIMA forecast outputs and writes new decision-support artifacts. The original scripts, datasets, forecasts, plots, validation procedures, and conclusions remain unchanged.

The new layer answers:

> Based on the historical evidence and the existing 2025-2026 forecast, what could happen next and what should decision-makers do?

## 2. Reused evidence

- `output/tables/inbound_tourism_forecast_2025_2026.csv`: existing monthly SARIMA point forecasts.
- `output/tables/annual_projected_totals_2025_2026.csv`: existing annual forecast totals.
- `data/final/country_wise_tourism.csv`: existing source-market arrivals, shares, and regions.
- `output/tables/eda_monthly_seasonality.csv`: existing seasonality index and categories.
- `output/tables/eda_annual_summary.csv`: existing historical annual context.

No hotel occupancy, ADR, RevPAR, visitor expenditure, or causal policy data is fabricated. Recommendations are demand-planning implications, not estimates of hotel financial performance.

## 3. Future scenarios

The existing SARIMA point forecast is retained as the **Baseline**. Two transparent planning sensitivities are added:

| Scenario | Adjustment | Interpretation |
|---|---:|---|
| Conservative | -15% | Demand pressure from connectivity, visa, geopolitical, or macroeconomic friction. |
| Baseline | 0% | Existing SARIMA point forecast. |
| Optimistic | +15% | Upside from stronger connectivity, marketing, or policy support. |

These are what-if planning cases, not replacement statistical forecasts. The calculation is:

$$
\text{Scenario arrivals}_{t} = \max(0,\ \text{existing forecast arrivals}_{t} \times (1 + \text{adjustment}))
$$

Outputs:

- `output/tables/future_scenarios_monthly.csv`
- `output/tables/future_scenarios_annual.csv`
- `output/plots/10_future_scenarios_2025_2026.png`

## 4. Source-market prioritization

The source-market screen combines three observable signals from the existing country table:

- Current scale: 2024 market share, weight 50%.
- Recent recovery: percentage change in arrivals from 2022 to 2024, or 2023 to 2024 when a market is absent from the 2022 top-15 table, weight 30%.
- Persistence: presence in each of 2022, 2023, and 2024, weight 20%.

The resulting score is a portfolio-planning index, not a prediction of incremental campaign ROI. It supports three roles:

- **Priority 1: defend and expand:** protect connectivity and conversion in large, persistent markets.
- **Priority 2: grow selectively:** run focused campaigns and partnership tests before scaling.
- **Priority 3: diversify and test:** reduce concentration risk through measured pilots.

Outputs:

- `output/tables/future_source_market_prioritization.csv`
- `output/plots/11_source_market_prioritization.png`

## 5. Seasonal operating calendar

The existing seasonality categories are translated into operational actions:

- **High peak / winter:** protect room, transport, and staffing capacity; confirm inventory early.
- **Shoulder:** maintain flexible inventory and target events, business travel, and conversion campaigns.
- **Low season:** use tactical promotions, maintenance windows, and domestic or regional demand offsets.

Output:

- `output/tables/future_seasonal_operating_calendar.csv`

## 6. Decision-support recommendations

### Tourism boards and policymakers

1. Retain core marketing and connectivity in the largest source markets while using diversification pilots for markets with lower current share.
2. Use the conservative scenario as a stress-test case for airport, visa-processing, and destination-capacity planning.
3. Use the optimistic scenario as an upside capacity trigger, especially before winter months.

### Hotel operators and hospitality planners

1. Plan peak-season inventory and staffing against the baseline forecast, then test whether the optimistic case can be absorbed without service degradation.
2. Use the low-season calendar to schedule maintenance and target domestic, MICE, wellness, or extended-stay demand without claiming that these segments were measured in the source data.
3. Treat the source-market score as a marketing prioritization screen, not as a substitute for property-level booking, ADR, or RevPAR data.

### Airlines and destination managers

1. Protect winter connectivity where the seasonal index is highest.
2. Evaluate route and campaign support through conservative, baseline, and optimistic demand bands.
3. Monitor the top-two source-market concentration alongside diversification indicators so growth does not increase unmanaged exposure.

## 7. Limitations

- The scenario adjustments are planning sensitivities and are not probabilistic confidence intervals.
- The source-market index does not measure marketing cost, profitability, elasticity, or causal response.
- No property-level hotel data exists in the project, so capacity recommendations remain demand-indicator guidance.
- The existing forecast intervals widen materially over the 24-month horizon; scenario outputs should be reviewed when new official arrivals are available.
