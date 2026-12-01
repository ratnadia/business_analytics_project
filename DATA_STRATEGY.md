# DATA STRATEGY: INBOUND TOURISM AND HOSPITALITY IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Document:** Data Strategy & Analytical Architecture  
**Author:** Business Analytics Research Team  

---

## 1. Strategic Analytical Objectives

This Business Analytics project analyzes the volume, seasonality, source market structure, pandemic disruption, and recovery trajectory of inbound foreign tourism into India, and establishes empirical implications for hospitality capacity planning.

The project addresses four core analytical pillars:
1. **Macro Temporal Dynamics & Forecasting:** High-frequency monthly Foreign Tourist Arrivals (FTAs) to model seasonal elasticity, quantify COVID disruption, track recovery milestones, and forecast future demand.
2. **Geographical Source Market Analysis:** Inbound nationality patterns, identifying top origin countries, market shares, regional diversification, and shift in demand post-COVID.
3. **Heritage & Spatial Demand Distribution:** Analysis of Centrally Protected ASI Ticketed Monuments across 26 circles to measure destination-level tourist density and differential impacts on domestic vs. foreign visitor segments.
4. **Hospitality Infrastructure Implications:** Translating inbound demand volume, seasonal concentration, and regional visitor flows into strategic capacity, staffing, and revenue-management guidelines without fabricating non-existent hotel microdata.

---

## 2. Dataset Classification & Role Allocation

### A. PRIMARY DATASET: National Monthly Foreign Tourist Arrivals (`fta_monthly_manual.csv` + 2020 Official Bridge)
- **Role:** Primary Time-Series Backbone.
- **Source:** Market Research Division, Ministry of Tourism (MoT), Government of India (compiled across official annual releases).
- **Temporal Granularity:** Monthly from January 2019 to December 2024 (72 continuous months).
- **Core Measure:** Foreign Tourist Arrivals (FTAs).
- **Justification for Selection:** 
  - Standardized monthly frequency allows precise measurement of annual seasonality, peak vs. trough cycles, and shocks.
  - Covers the three distinct macroeconomic phases: Pre-COVID Baseline (2019), Pandemic Contraction (2020–2021), and Post-Pandemic Reopening & Recovery (2022–2024).
  - Unbroken continuity provides the prerequisite data structure for statistical time-series decomposition, exponential smoothing (ETS), and ARIMA modeling.

### B. SECONDARY DATASETS

#### 1. Heritage & Monument Visitors (`archive (1)/India-Tourism-Statistics-2021-Table-5.2.3.csv`)
- **Role:** Micro-Spatial Demand Disruption & Heritage Asset Analysis.
- **Source:** Archaeological Survey of India (ASI) & Ministry of Tourism (Table 5.2.3).
- **Granularity:** Monument-level (178 heritage monuments across 26 regional circles).
- **Core Measures:** Domestic Ticketed Visitors, Foreign Ticketed Visitors, and YoY Growth Rates (FY 2019-20 vs FY 2020-21).
- **Justification for Selection:** Provides granular evidence of how inbound foreign tourists concentrate in specific cultural clusters (e.g., Agra, Delhi, Jaipur, Southern temples) and demonstrates the severity of the pandemic shock on foreign visitation (-98% to -99% drops) relative to domestic visits.

#### 2. Historical Quarterly Time Series (`archive/q1.csv`, `q2.csv`, `q3.csv`, `q4.csv`)
- **Role:** Long-Term Quarterly Seasonality & Structural Growth Benchmark.
- **Source:** Kaggle Inbound Tourism Archive (derived from MoT quarterly distributions).
- **Granularity:** Quarterly from 2005 to 2016 (48 consecutive quarters).
- **Core Measure:** Quarterly FTAs (`y`).
- **Justification for Selection:** Provides a multi-year pre-pandemic historical baseline demonstrating how India expanded from 3.92 million FTAs in 2005 to 8.80 million in 2016.

#### 3. Top Source Countries Cross-Section (`Tourism Statistics Report 2023.doc` & `f05710f095a37efcd0b26fac71ff1949.pdf`)
- **Role:** Origin Country Market Share & Shift Analysis.
- **Source:** Ministry of Tourism Table 8 (2022, 2023) and Table 2.1.3 (2019, 2024).
- **Granularity:** Country-level arrivals, market share percentages, and ranks for the Top 15 source markets.
- **Core Measure:** Country-wise FTAs.
- **Justification for Selection:** Essential for international market prioritization, risk diversification analysis, and tailored airline/hospitality marketing.

### C. GOVERNMENT VALIDATION SOURCES (Official Ground Truth)
- **Reports Used:**
  - *India Tourism Statistics at a Glance 2020* (`Tourism Statistics for year 2019_0.doc`)
  - *India Tourism Statistics at a Glance 2021* (`Tourism Statistics for year 2020.doc`)
  - *India Tourism Statistics at a Glance 2022* (`Tourism Statistics for year 2021.doc`)
  - *India Tourism Statistics at a Glance 2023* (`Tourism-Statistics-for-year-2022.doc`)
  - *India Tourism Statistics at a Glance 2024* (`Tourism Statistics Report 2023.doc`)
  - *India Tourism Statistics at a Glance 2024/2025 Provisional* (`f05710f095a37efcd0b26fac71ff1949.pdf`)
  - *India Tourism Statistics 2023 Comprehensive Book* (`India Tourism Statistics 2023-English (1).pdf`)
- **Validation Role:** 
  1. Validate annual totals across all secondary and processed datasets.
  2. Verify that monthly figures sum exactly to official published annual totals.
  3. Reconcile source country shares and rankings.
  4. Supply official contextual notes on policy changes (e.g., suspension of commercial international flights on March 22, 2020; resumption of scheduled flights on March 27, 2022; e-visa restoration).

---

## 3. Variable Selection, Derivations, and Exclusions

### 3.1 Variables Included

| Target Dataset | Variable Name | Data Type | Origin | Analytical Purpose |
|---|---|---|---|---|
| `national_tourism_time_series` | `date` | Date (`YYYY-MM-01`) | Derived | Time-series indexing for modeling and plotting. |
| `national_tourism_time_series` | `year` | Integer | Original | Annual trend aggregation. |
| `national_tourism_time_series` | `month` | Character / Factor | Original | Monthly seasonality and cycle analysis. |
| `national_tourism_time_series` | `tourist_arrivals` | Integer | Original | Primary metric: monthly Foreign Tourist Arrivals (FTAs). |
| `national_tourism_time_series` | `yoy_growth` | Numeric | Derived | Percentage change over same month of previous year. |
| `national_tourism_time_series` | `covid_period` | Character / Factor | Derived | Structural phase: `Pre-COVID` (2019), `COVID Shock` (2020-2021), `Recovery` (2022-2024). |
| `country_wise_tourism` | `year` | Integer | Original | Cross-sectional year comparison (2019, 2022, 2023, 2024). |
| `country_wise_tourism` | `country` | Character | Original | Source nation name. |
| `country_wise_tourism` | `tourist_arrivals` | Integer | Original | Annual FTAs from source country. |
| `country_wise_tourism` | `market_share` | Numeric | Original / Derived | Percentage of total national FTAs contributed by country. |
| `country_wise_tourism` | `rank` | Integer | Original | Market ranking (1 to 15, plus Others). |
| `country_wise_tourism` | `region` | Character | Derived | Continental / regional grouping (e.g., South Asia, North America, Western Europe). |
| `monument_visitors_analysis` | `circle` | Character | Original | ASI administrative circle / region. |
| `monument_visitors_analysis` | `monument_name` | Character | Original | Name of protected heritage site. |
| `monument_visitors_analysis` | `domestic_2019_20` | Integer | Original | Pre-COVID baseline domestic visitors. |
| `monument_visitors_analysis` | `foreign_2019_20` | Integer | Original | Pre-COVID baseline foreign visitors. |
| `monument_visitors_analysis` | `domestic_2020_21` | Integer | Original | COVID period domestic visitors. |
| `monument_visitors_analysis` | `foreign_2020_21` | Integer | Original | COVID period foreign visitors. |
| `monument_visitors_analysis` | `foreign_growth_pct` | Numeric | Original | Percent drop in foreign monument visits. |
| `monument_visitors_analysis` | `is_subtotal` | Logical | Derived | Indicator flag to isolate aggregate circle subtotals from individual monuments. |

### 3.2 Variables Ignored / Excluded
- **Anonymized Features `f1` through `f41` in `archive/q1.csv` to `q4.csv`:** Excluded from descriptive reporting and country-level modeling because column definitions are omitted by the source uploader. Only the target quarterly arrivals (`y`) is utilized.
- **Circle Subtotal Rows during monument-level ranking:** Rows labeled `Total` within `archive (1)/India-Tourism-Statistics-2021-Table-5.2.3.csv` will be flagged and excluded from monument-level ranking distributions to avoid double-counting.

---

## 4. Incompatible Measures: Strict Segregation Rules

To maintain academic rigor and analytical validity, the project enforces strict segregation between different tourism metrics:

```mermaid
graph TD
    A[Total Cross-Border Border Inflow] --> B[Foreign Tourist Arrivals - FTAs]
    A --> C[Arrivals of Non-Resident Indians - NRIs]
    B & C --> D[International Tourist Arrivals - ITAs]
    
    E[State & Regional Domestic Flow] --> F[Foreign Tourist Visits - FTVs]
    E --> G[Domestic Tourist Visits - DTVs]
    
    H[Site-Specific Attraction Flow] --> I[Ticketed Monument Entries]
    
    style B fill:#bbf,stroke:#333,stroke-width:2px
    style D fill:#f9f,stroke:#333,stroke-width:1px
    style F fill:#ffe,stroke:#333,stroke-width:1px
    style I fill:#dfd,stroke:#333,stroke-width:1px
```

1. **FTAs vs. ITAs:** FTAs exclusively count foreign passport holders. ITAs include Indian passport holders residing abroad (NRIs). In 2023, FTAs = 9.52M while ITAs = 18.89M. They must **never** be merged or chained into a single time series.
2. **FTAs vs. FTVs:** Foreign Tourist Visits (FTVs) count visits across state borders. Because an international visitor typically travels to multiple states (e.g., Delhi $\to$ Agra $\to$ Jaipur), aggregate FTVs (~30M in 2019) are roughly three times greater than FTAs (10.93M). They represent state-level dispersion, not port entries.
3. **FTVs vs. DTVs:** Domestic Tourist Visits represent local mobility within India (exceeding 1.7 billion visits). They cannot be treated as inbound foreign tourism.
4. **Monument Visits:** Represent site-specific ticket sales, not individual persons.

---

## 5. Potential Data Quality Issues & Mitigation Strategy

1. **Missing 2020 Monthly Observations in Raw Manual CSV:**
   - *Problem:* `fta_monthly_manual.csv` omits all 12 months of 2020, which would break time-series models requiring equal intervals.
   - *Mitigation:* We extract official 2020 monthly data directly from MoT Table 2.3.1 (published in *India Tourism Statistics at a Glance 2022*). We document this source in the cleaning logs and metadata.
2. **Subtotals Embedded in Tabular Rows:**
   - *Problem:* `archive (1)/India-Tourism-Statistics-2021-Table-5.2.3.csv` contains circle subtotals (`Total`) intermingled with individual monuments.
   - *Mitigation:* Filter out `Total` rows when evaluating individual monuments; use subtotal rows only for circle-level comparisons.
3. **Trailing Spaces in Column Headers:**
   - *Problem:* The monument dataset contains column headers with trailing whitespace (e.g., `'Name of the Monument '`).
   - *Mitigation:* Apply `janitor::clean_names()` to standardize all column names into clean, snake_case identifiers.
4. **Boundary Condition in Growth Rates:**
   - *Problem:* When baseline arrivals are 0, percentage growth is mathematically undefined (`NA` or `Inf`).
   - *Mitigation:* Explicitly handle zero-denominator cases without imputing arbitrary values.

---
*End of Data Strategy document.*
