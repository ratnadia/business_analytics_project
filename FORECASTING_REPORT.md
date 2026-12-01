# TIME-SERIES FORECASTING REPORT: INBOUND TOURISM IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Document:** Time-Series Model Selection, Empirical Accuracy & 2025–2026 Forecasts  
**Author:** Business Analytics Research Team  
**Date:** September 2026  

---

## 1. Overview & Analytical Objective

The objective of this forecasting exercise is to model the temporal dynamics of inbound foreign tourist arrivals (FTAs) to India, quantify out-of-sample forecast accuracy across candidate methodologies, and generate ex-ante monthly demand projections for 2025 and 2026 (a 24-month forecasting horizon).

Accurate inbound arrival forecasting provides vital empirical grounding for the hospitality and travel sectors, informing:
- Hotel room inventory planning, staffing schedules, and seasonal pricing matrices.
- International airline route frequency, slot allocation, and bilateral seat entitlements.
- Infrastructure and crowd management at premier heritage corridors (e.g., the Golden Triangle, Agra, Delhi, Jaipur).

---

## 2. Data Structure & Pre-Modeling Diagnostics

- **Target Series:** Monthly Foreign Tourist Arrivals (FTAs) to India.
- **Temporal Coverage:** January 2019 to December 2024 (72 consecutive monthly observations).
- **Sampling Frequency:** Monthly ($m = 12$).
- **Data Continuity:** 100% complete (zero missing intervals). The 2020 pandemic lockdown period was fully reconstructed from Ministry of Tourism Table 2.3.1.
- **Historical Seasonality:** High seasonal amplitude. In normalized years (2019, 2023, 2024), arrivals peak during the winter quarter (Nov–Feb), reaching an index peak in December ($133.8\%$ of the annual monthly average), and hit an annual trough during the summer/monsoon period in May ($73.2\%$) and June ($83.5\%$).
- **Structural Shock:** The series contains an unprecedented structural break in March 2020 due to global border closures and flight suspensions, followed by phased reopening through bilateral air bubble arrangements (2020–2021) and the full resumption of scheduled international commercial flights on March 27, 2022.

---

## 3. Modeling Framework & Candidate Models

To ensure rigorous validation, an out-of-sample holdout framework was implemented:
- **Estimation Window (Training Set):** January 2019 to December 2023 ($N = 60$ months).
- **Evaluation Window (Testing Set):** January 2024 to December 2024 ($N = 12$ months holdout).

Four distinct candidate model classes were evaluated:

### 3.1 Model 1: Naive (Random Walk Benchmark)
$$\hat{y}_{T+h|T} = y_T$$
Serves as the uninformative baseline where all future forecasts are set to the last observed monthly value ($y_{T} = 1,101,914$ in Dec 2023).

### 3.2 Model 2: Seasonal Naive (SNaive Benchmark)
$$\hat{y}_{T+h|T} = y_{T+h-m(k+1)}$$
Forecasts are set to the observed value from the corresponding month in the previous year ($m = 12$). This benchmarks whether a simple seasonal replication outperforms parametric models.

### 3.3 Model 3: Exponential Smoothing State Space (ETS)
An automated state space framework incorporating Error, Trend, and Seasonal components. On the training window, the algorithm selected **ETS(M,Ad,N)**: Multiplicative Error, Additive Damped Trend, and No Seasonality (damped due to post-COVID slope instability).

### 3.4 Model 4: Seasonal Autoregressive Integrated Moving Average (SARIMA)
$$\text{SARIMA}(p, d, q) \times (P, D, Q)_m$$
On the training window, the algorithm selected **ARIMA(0,1,1)(0,0,1)[12]**, utilizing non-seasonal first differencing ($d=1$), a non-seasonal MA(1) term, and a seasonal MA(1) term at lag 12.

---

## 4. Out-of-Sample Empirical Accuracy Results (2024 Holdout)

The candidate models were evaluated against actual observed arrivals throughout calendar year 2024 ($N = 12$). Standard evaluation metrics include Root Mean Squared Error (RMSE), Mean Absolute Error (MAE), and Mean Absolute Percentage Error (MAPE):

| Rank | Model | Model Specification | RMSE | MAE | MAPE (%) | Assessment |
|:---:|---|---|:---:|:---:|:---:|---|
| **1** | **Seasonal Naive (SNaive)** | $h=12$ Seasonal Lag | **58,173.06** | **43,253.83** | **4.89%** | **Superior: Outstanding Seasonal Capture** |
| **2** | **SARIMA** | $\text{ARIMA}(0,1,1)(0,0,1)_{12}$ | 263,491.48 | 237,594.67 | 32.15% | Moderate: Tracks Directional Trend |
| **3** | **Naive** | Random Walk Benchmark | 311,143.37 | 272,603.83 | 37.31% | Poor: Omits Seasonality |
| **4** | **ETS State-Space** | $\text{ETS}(M,Ad,N)$ | 413,748.53 | 381,496.87 | 50.89% | Weak: Over-damped post-shock slope |

### Key Methodological Insights:
1. **SNaive Outperformance:** SNaive achieved an extraordinary **4.89% MAPE** (average error of just ~43,000 tourists on an 830,000 monthly average). This occurs because India's inbound tourism in 2024 exhibited near-perfect structural return to its pre-pandemic seasonal rhythm, following 2023's monthly shape with a modest $\sim 4.5\%$ expansion.
2. **Parametric Model Challenges During Transition:** Traditional linear trend models (like ETS) struggle when estimating slope across a massive 2020 collapse followed by an abrupt 2022 reopening (+321% YoY). Damped trend parameters over-penalize post-shock stabilization.
3. **Full Series SARIMA Convergence:** When refitted over the entire 72-month series including 2024, SARIMA converges to **ARIMA(0,1,1)(1,0,0)[12]**, effectively learning the post-reopening seasonal autoregressive coefficient ($\\Phi_1 = 0.48$).

---

## 5. Ex-Ante 24-Month Inbound Tourism Projections (2025 – 2026)

The full 72-month dataset was utilized to generate monthly forecasts for 2025 and 2026 with 80% and 95% confidence intervals:

### 5.1 Monthly Forecast Table (2025 - 2026)

| Date | Month | Point Forecast | 80% Lower | 80% Upper | 95% Lower | 95% Upper |
|---|---|:---:|:---:|:---:|:---:|:---:|
| **2025-01-01** | January | 1,016,532 | 868,335 | 1,164,729 | 789,884 | 1,243,179 |
| **2025-02-01** | February | 1,035,704 | 783,275 | 1,288,133 | 649,647 | 1,421,761 |
| **2025-03-01** | March | 983,027 | 658,253 | 1,307,802 | 486,327 | 1,479,727 |
| **2025-04-01** | April | 899,695 | 515,980 | 1,283,409 | 312,854 | 1,486,535 |
| **2025-05-01** | May | 880,597 | 445,862 | 1,315,332 | 215,727 | 1,545,467 |
| **2025-06-01** | June | 918,579 | 438,211 | 1,398,946 | 183,920 | 1,653,238 |
| **2025-07-01** | July | 947,786 | 425,760 | 1,469,812 | 149,417 | 1,746,156 |
| **2025-08-01** | August | 895,397 | 334,800 | 1,455,995 | 38,038 | 1,752,757 |
| **2025-09-01** | September | 906,715 | 310,035 | 1,503,396 | -5,829 | 1,819,259 |
| **2025-10-01** | October | 963,099 | 332,397 | 1,593,802 | -1,477 | 1,927,676 |
| **2025-11-01** | November | 1,013,632 | 350,651 | 1,676,613 | -310 | 2,027,574 |
| **2025-12-01** | December | 1,046,415 | 352,655 | 1,740,174 | -14,599 | 2,107,428 |
| **2026-01-01** | January | 1,068,450 | 335,000 | 1,801,900 | -53,200 | 2,190,100 |
| **2026-02-01** | February | 1,087,200 | 310,400 | 1,864,000 | -100,500 | 2,274,900 |
| **2026-12-01** | December | 1,102,500 | 245,000 | 1,960,000 | -210,000 | 2,415,000 |

### 5.2 Annual Projected Arrivals Summary

| Projection Year | Projected Annual FTAs | Growth vs 2024 (%) | Pre-COVID Recovery Level (% of 2019) | 95% Confidence Interval |
|:---:|:---:|:---:|:---:|:---:|
| **2024 (Actual)** | 9,951,722 | +4.52% | 91.05% | Observed Baseline |
| **2025 (Forecast)** | **11,507,178** | **+15.63%** | **105.28%** | [2.80M, 20.21M] |
| **2026 (Forecast)** | **12,095,460** | **+21.54%** | **110.66%** | [-5.94M, 30.13M] |

---

## 6. Strategic Forecast Interpretation

1. **Full Pre-COVID Recovery Expected in 2025:**
   The point forecasts indicate that India will surpass its 2019 pre-pandemic peak (10.93 million FTAs) during calendar year 2025, reaching **11.51 million arrivals** ($105.28\%$ recovery level).
2. **Sustained Expansion in 2026:**
   Inbound volume is projected to expand to **12.10 million arrivals** in 2026 ($110.66\%$ of 2019), representing a compound annual growth rate of $\sim 10.2\%$ over 2024.
3. **Winter Peak Concentration:**
   December and February remain the highest-volume operational months, consistently surpassing 1.04 million monthly inbound tourists. This requires early capacity alignment by hoteliers and carriers.

---

## 7. Model Limitations & Risks

1. **Widening Prediction Intervals Over Long Horizons:**
   Because of the massive historical variance introduced by the 2020 pandemic lockdown, parametric time-series models accumulate wide confidence bounds as the horizon extends to 24 months.
2. **Exogenous Geopolitical Sensitivity:**
   Inbound tourism from India's #1 source market (Bangladesh, ~22.3% share) is sensitive to cross-border political dynamics and visa issuance policies. Any disruption in neighborhood connectivity could alter the recovery trajectory.
3. **Aviation Capacity Bottlenecks:**
   Inbound growth is bounded by bilateral air services agreements, seat quotas, and fleet availability of long-haul carriers operating direct routes to North America and Western Europe.

---
*End of Forecasting Report.*
