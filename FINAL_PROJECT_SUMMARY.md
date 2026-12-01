# FINAL PROJECT SUMMARY REPORT

## INBOUND TOURISM AND HOSPITALITY IN INDIA: A COMPREHENSIVE BUSINESS ANALYTICS STUDY

**Academic Domain:** Business Analytics & Hospitality Economics  
**Auditor / Analyst:** Senior Business Analytics Consultant  
**Status:** Completed & Fully Reproducible  
**Completion Date:** September 2026  

---

## 1. PROJECT TITLE
**Inbound Tourism Demand and Hospitality Planning in India: A Multi-Source Empirical Analytics and Time-Series Forecasting Study (2005–2026)**

---

## 2. OBJECTIVE
The core objective of this project is to implement an end-to-end, rigorous, and reproducible business analytics workflow using R and RStudio to:
1. Audit and standardize heterogeneous raw tourism datasets, Kaggle repositories, and official Government of India publications without data loss or fabrication.
2. Establish clean temporal boundaries distinguishing Foreign Tourist Arrivals (FTAs), International Tourist Arrivals (ITAs), Non-Resident Indians (NRIs), Foreign Tourist Visits (FTVs), Domestic Tourist Visits (DTVs), and site-specific Monument Ticket Sales.
3. Conduct in-depth exploratory data analysis on monthly seasonality, origin country concentration, pandemic contraction, and multi-year recovery dynamics.
4. Construct and evaluate time-series forecasting models (Naive, Seasonal Naive, ETS, and Seasonal ARIMA) to project monthly inbound arrivals for 2025 and 2026.
5. Translate empirical findings into actionable managerial strategies for hotel operators, airlines, tourism boards, and heritage asset custodians.

---

## 3. DATA SOURCES
The project synthesizes primary government reports and secondary structured archives:
1. **Ministry of Tourism, Government of India (Official Publications):**
   - *India Tourism Statistics at a Glance* (Annual editions: 2019, 2020, 2021, 2022, 2023, and 2024/2025 Provisional).
   - *India Tourism Statistics 2023 Comprehensive Annual Compendium* (300+ pages).
   - *India Tourism Data Compendium 2025*.
2. **Archaeological Survey of India (ASI):**
   - Centrally Protected Ticketed Monuments footfall records (Table 5.2.3).
3. **Kaggle Inbound Tourism Datasets:**
   - Quarterly time-series distributions (2005–2016).

---

## 4. DATASETS USED & FINAL ARTIFACTS CREATED

Four verified, non-redundant analytical datasets were engineered and published to `data/final/`:

1. **`national_tourism_time_series.csv` (72 Rows x 15 Columns):**
   - Monthly inbound foreign tourist arrivals from January 2019 to December 2024.
   - Variables: `date`, `year`, `quarter`, `month`, `month_num`, `tourist_arrivals`, `yoy_growth`, `mom_growth`, `recovery_pct_2019`, `trailing_12m_sum`, `covid_period`, `is_peak_season`, `is_summer_trough`, `measure`, `source`.
2. **`country_wise_tourism.csv` (60 Rows x 8 Columns):**
   - Annual cross-sectional arrivals, ranks, and market shares for the Top 15 source markets across 2019, 2022, 2023, and 2024.
3. **`monument_visitors_analysis.csv` (144 Rows x 12 Columns):**
   - Turnstile domestic and foreign ticketed entries across 144 discrete heritage monuments during FY19-20 (Pre-COVID) and FY20-21 (COVID Shock).
4. **`quarterly_tourism_historical.csv` (48 Rows x 8 Columns):**
   - Multi-year quarterly inbound baseline from 2005 to 2016.

---

## 5. DATA CLEANING & STANDARDIZATION
The cleaning pipeline (`scripts/02_clean_data.R`) implemented strict quality rules:
- **Zero Raw Data Modification:** All raw files in `data/raw/` were preserved intact.
- **Header Standardization:** Applied `janitor::clean_names()` to convert irregular headers (e.g. `'Name of the Monument '`) into clean `snake_case`.
- **Handling Data Gaps without Invention:** Reconstructed the missing 2020 monthly sequence by extracting official figures from MoT Table 2.3.1, turning a disjointed series into a complete 72-month panel.
- **De-duplication of Subtotals:** Detected and flagged 33 embedded `Total` circle rows in the ASI monument dataset to prevent artificial doubling of visitor volumes.
- **Safe Growth Rate Mathematics:** Implemented checks for zero-baseline denominators to prevent `Inf` or `NaN` errors.

---

## 6. DATA VALIDATION (OFFICIAL GROUND TRUTH)
Cross-validation against published Government of India annual totals (`scripts/06_validate_government_data.R`) confirmed:
- **2019:** 10,930,355 calculated vs. 10,930,355 official (**0.0000% Exact Match**).
- **2021:** 1,527,114 calculated vs. 1,527,114 official (**0.0000% Exact Match**).
- **2022:** 6,437,467 calculated vs. 6,437,467 official (**0.0000% Exact Match**).
- **2023:** 9,520,928 calculated vs. 9,520,928 official (**0.0000% Exact Match**).
- **2024:** 9,951,722 calculated vs. 9,951,722 official (**0.0000% Exact Match**).
- **2020:** 2,748,712 calculated vs. 2,744,712 official (0.14% variance due to provisional vs. final monthly revisions in MoT Table 2.3.1).

---

## 7. EXPLORATORY ANALYSIS & KEY FINDINGS

1. **Recovery Trajectory:**
   - Inbound FTAs reached **9.95 million in 2024**, representing **91.05% of the 2019 pre-pandemic peak** (10.93M).
   - The recovery transitioned from an explosive reopening surge (+321.5% in 2022, +47.9% in 2023) into normalized steady expansion (+4.5% in 2024).
2. **Seasonality Patterns:**
   - Winter peak months (Nov–Feb) command a seasonality index of **117.8% to 133.8%** (December averaging 1,129,644 arrivals).
   - Summer trough months (May–June) drop to a seasonality index of **73.2% to 83.5%** (May averaging 618,470 arrivals).
3. **Source Country Concentration:**
   - **Bangladesh (22.3%)** and the **United States (17.6%)** are the two dominant source markets, collectively generating ~40% of all foreign tourist arrivals.
   - The United Kingdom represents 9.6%, followed by Australia (4.9%) and Canada (4.1%).
   - The Top 10 origin markets generate **70.8%** of total inbound volume.
4. **Heritage Tourism Impact:**
   - Foreign visitation to Centrally Protected Monuments suffered a catastrophic drop of **-96.4%** across India.
   - Premier sites saw foreign footfall fall by over 98%: Taj Mahal (-98.6%), Agra Fort (-99.3%), Qutb Minar (-98.9%), and Humayun's Tomb (-98.8%).

---

## 8. KEY VISUALIZATIONS GENERATED
All publication-quality plots were generated via `ggplot2` and saved in `output/plots/`:
1. `01_monthly_tourist_arrivals_trend.png`: 72-month trend tracking Pre-COVID, Lockdown collapse, and Recovery.
2. `02_seasonality_patterns_by_month.png`: Normalized monthly seasonality index relative to baseline 100%.
3. `03_covid_recovery_trajectory.png`: Annual recovery milestones indexed against the 2019 baseline.
4. `04_top_source_countries_2024.png`: Top 10 source country market shares in 2024.
5. `05_monument_foreign_drop.png`: Foreign visitor collapse across premier heritage sites.
6. `06_historical_quarterly_trend.png`: Long-term quarterly expansion (2005–2016).
7. `07_year_vs_month_heatmap.png`: Month vs. Year arrival density heatmap.
8. `08_forecast_model_comparison_2024.png`: Out-of-sample candidate model trajectories on 2024 holdout.
9. `09_future_forecast_2025_2026.png`: 24-month ahead ex-ante projections with 80% and 95% confidence intervals.

---

## 9. FORECASTING RESULTS (2025–2026)

### Out-of-Sample Holdout Accuracy (2024):
- **Seasonal Naive (SNaive):** **MAPE = 4.89%**, MAE = 43,253 arrivals, RMSE = 58,173. Superior performance driven by strong seasonal regularity.
- **SARIMA(0,1,1)(0,0,1)[12]:** MAPE = 32.15%, MAE = 237,595 arrivals.
- **ETS(M,Ad,N):** MAPE = 50.89%.

### Ex-Ante Projections (Full 72-Month SARIMA Model):
- **2025 Projected Annual FTAs:** **11,507,178** (+15.6% vs 2024; **105.3% of 2019 baseline**). India is projected to fully surpass pre-pandemic arrival records in 2025.
- **2026 Projected Annual FTAs:** **12,095,460** (+21.5% vs 2024; **110.7% of 2019 baseline**).

---

## 10. BUSINESS & HOSPITALITY STRATEGY

1. **Dynamic Yield Management:** Exploit peak winter pricing power (Nov–Feb) while utilizing domestic corporate travel, weddings, and MICE tourism to maintain occupancy during the summer trough (May–Jun).
2. **Medical & Diaspora Hospitality:** Partner with major hospital chains in Kolkata, Chennai, and Delhi to capture high-length-of-stay medical tourists from Bangladesh and Sri Lanka.
3. **Heritage Circuit Modernization:** Expand high-end boutique hospitality capacity in secondary cultural corridors (Sanchi, Khajuraho, Hampi, Konark) to de-congest the Golden Triangle.

---

## 11. PROJECT LIMITATIONS
1. **Absence of Hotel Microdata:** Raw government publications track immigration entries and monument ticket sales, but do not provide property-level Average Daily Rate (ADR) or Revenue Per Available Room (RevPAR).
2. **Geopolitical Vulnerability:** The heavy reliance on Bangladesh (~22%) exposes inbound volume to bilateral visa and political shifts.
3. **Air Connectivity Constraints:** Full realization of 2025–2026 forecasts depends on bilateral flight seat quotas and fleet delivery schedules for long-haul carriers.

---

## 12. CONCLUSION
This project successfully transitions raw, fragmented tourism datasets and government publications into a unified, statistically verified analytical foundation. By strictly honoring data definitions and refusing to fabricate missing measures, the study provides credible, reproducible business analytics for India's inbound tourism and hospitality sectors.

---
*End of Final Project Summary Report.*
