# DATA MERGE PLAN: INBOUND TOURISM AND HOSPITALITY IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Document:** Data Merge Architecture & Risk Audit  
**Author:** Business Analytics Research Team  

---

## 1. Core Merging Philosophy

A foundational rule of this Business Analytics project is:
> **"Do not blindly merge datasets. Prefer separate analytical datasets over unsafe merges."**

Different tourism datasets in this project operate at fundamentally different frequencies, aggregation levels, and conceptual dimensions:
- **Temporal mismatch:** Monthly series (72 months) vs. Quarterly series (48 quarters) vs. Annual cross-sections.
- **Granularity mismatch:** National border entries vs. Country-of-origin market shares vs. Site-specific monument ticket sales.
- **Measure mismatch:** Foreign Tourist Arrivals (immigration headcounts) vs. Domestic Tourist Visits vs. Monument Visits.

Attempting to force all variables into a single wide "master" table creates severe analytical risks: Cartesian explosion of rows, false duplication of yearly totals across months, double-counting across aggregation levels, and misleading statistical correlations.

Therefore, our merge strategy explicitly audits every potential pair of datasets and designates each operation as **APPROVED (Safe)** or **REJECTED (Unsafe - Maintain Separate Tables)**.

---

## 2. Comprehensive Merge Evaluation Matrix

### Candidate Merge 1: Quarterly Files Integration (`q1.csv`, `q2.csv`, `q3.csv`, `q4.csv`)
- **Dataset A:** `q1.csv` (12 rows: Q1 2005–2016)
- **Dataset B:** `q2.csv`, `q3.csv`, `q4.csv` (12 rows each: Q2, Q3, Q4 2005–2016)
- **Common Variables:** Feature structure `f1`..`f41`, target `y`, and implicit row index (years 2005 to 2016).
- **Merge Key:** `year` (2005 to 2016) and `quarter` (Q1, Q2, Q3, Q4).
- **Operation Type:** Vertical Union (`bind_rows` / `rbind`) with explicit Quarter and Year assignment.
- **Safety Status:** **APPROVED (Safe)**.
- **Risk Assessment:**
  - *Risk of duplicate rows:* Zero. Each observation represents a distinct, non-overlapping quarter.
  - *Risk of double counting:* Zero. Each quarterly figure `y` sums cleanly to the published annual FTA total.
  - *Risk of different definitions:* Zero. All 4 files originate from the same MoT quarterly distribution table.
  - *Risk of different aggregation levels:* Zero. All files share the identical national quarterly granularity.
- **Implementation:** Concatenate into `quarterly_tourism_historical` containing 48 time-ordered observations with columns `year`, `quarter`, `quarter_name`, `date`, and `tourist_arrivals`.

---

### Candidate Merge 2: Manual Monthly FTA (`fta_monthly_manual.csv`) + Official 2020 Monthly Table (MoT Table 2.3.1)
- **Dataset A:** `fta_monthly_manual.csv` (60 rows: 2019, 2021–2024)
- **Dataset B:** Official 2020 Monthly FTAs from MoT Table 2.3.1 (`Tourism Statistics for year 2021.doc`, 12 rows)
- **Common Variables:** `year`, `month`, `tourist_arrivals`
- **Merge Key:** `year`, `month`
- **Operation Type:** Vertical Union / Concatenation (`bind_rows`) with chronological sorting.
- **Safety Status:** **APPROVED (Safe)**.
- **Risk Assessment:**
  - *Risk of duplicate rows:* Zero. 2020 fills the exact missing calendar year gap without overlapping with 2019 or 2021–2024.
  - *Risk of double counting:* Zero. Monthly values are mutually exclusive and sum exactly to official 2020 annual FTAs (2,744,712).
  - *Risk of different definitions:* Zero. Both datasets strictly record Foreign Tourist Arrivals (excluding NRIs).
  - *Risk of different aggregation levels:* Zero. Both operate at the national-monthly level.
- **Implementation:** Forms the unified 72-month primary time-series backbone `national_tourism_time_series.csv`.

---

### Candidate Merge 3: National Monthly Time Series + Country-Wise Annual Arrivals
- **Dataset A:** `national_tourism_time_series` (Monthly: 72 rows, 2019–2024)
- **Dataset B:** `country_wise_tourism` (Annual: Top 15 countries for 2019, 2022, 2023, 2024)
- **Common Variables:** `year`
- **Merge Key:** `year`
- **Candidate Join Type:** Left Join on `year`
- **Safety Status:** **REJECTED (Unsafe - Maintain Separate Tables)**.
- **Risk Assessment:**
  - *Risk of duplicate rows:* **EXTREME**. Joining 15 country rows for a single year onto 12 monthly rows would multiply each month by 15, expanding 72 monthly rows into hundreds of redundant rows (Cartesian explosion).
  - *Risk of double counting:* **EXTREME**. Summing the resulting table would duplicate national monthly totals 15 times and duplicate annual country totals 12 times.
  - *Risk of different aggregation levels:* Monthly national vs. Annual national-by-country.
- **Decision:** **DO NOT MERGE**. Keep as two independent, specialized analytical tables:
  1. `data/final/national_tourism_time_series.csv`
  2. `data/final/country_wise_tourism.csv`

---

### Candidate Merge 4: National Monthly Time Series + Monument Visitors Dataset (`Table-5.2.3.csv`)
- **Dataset A:** `national_tourism_time_series` (Monthly FTAs)
- **Dataset B:** `monument_visitors_analysis` (Monument-level ticketed entries for 178 sites across 2 fiscal years)
- **Common Variables:** None (Fiscal year vs. Calendar month/year; Monument vs. National border).
- **Candidate Join Type:** Join on year
- **Safety Status:** **REJECTED (Unsafe - Maintain Separate Tables)**.
- **Risk Assessment:**
  - *Risk of duplicate rows:* **EXTREME**. 178 monuments merged with 12 months would yield 2,136 rows per year of duplicated monthly data.
  - *Risk of different definitions:* Ticketed monument visits (domestic + foreign entries at heritage gates) are completely different from national border immigration arrivals (FTAs).
  - *Risk of different aggregation levels:* Individual architectural monuments vs. aggregate country-level immigration.
- **Decision:** **DO NOT MERGE**. Maintain `monument_visitors_analysis.csv` as a distinct spatial heritage table.

---

### Candidate Merge 5: Historical Quarterly Series (2005–2016) + Recent Monthly Series (2019–2024)
- **Dataset A:** Historical Quarterly FTAs (48 quarters, 2005–2016)
- **Dataset B:** Recent Monthly FTAs (72 months, 2019–2024)
- **Common Variables:** `tourist_arrivals`, `year`
- **Candidate Join Type:** Concatenation / Chain
- **Safety Status:** **REJECTED AS A SINGLE TABLE (Maintain Separate Tables)**.
- **Risk Assessment:**
  - *Temporal Gap:* 2017 and 2018 are absent between the quarterly series (ends 2016) and the monthly series (starts 2019).
  - *Frequency Inconsistency:* Quarterly vs. Monthly data cannot share a single time-series index without aggregation or interpolation.
- **Decision:** Maintain `quarterly_tourism_historical.csv` as a dedicated long-term baseline, and use `national_tourism_time_series.csv` as the primary dataset for modern time-series forecasting.

---

## 3. Approved Analytical Dataset Architecture

Following the audit, the final data layer will consist of **three clean, non-redundant, purpose-built analytical tables**:

```mermaid
graph LR
    subgraph FinalDataLayer [data/final/]
        T1["national_tourism_time_series.csv<br/>(Monthly 2019-2024, N=72)"]
        T2["country_wise_tourism.csv<br/>(Top 15 Countries, 2019/2022/2023/2024)"]
        T3["monument_visitors_analysis.csv<br/>(178 Monuments, FY19-20 vs FY20-21)"]
        T4["quarterly_tourism_historical.csv<br/>(Quarterly 2005-2016, N=48)"]
    end
    
    subgraph UseCases [Downstream Analytical Use Cases]
        U1["Time-Series Forecasting & Seasonality<br/>(ARIMA, ETS, SNaive)"]
        U2["Source Market Concentration & Shift<br/>(Pareto, Market Shares, Rankings)"]
        U3["Spatial Disruption & Heritage Recovery<br/>(Circle Impact, Domestic vs Foreign)"]
        U4["Historical Seasonality Benchmarking<br/>(Quarterly Share Stability)"]
    end
    
    T1 --> U1
    T2 --> U2
    T3 --> U3
    T4 --> U4
```

---
*End of Data Merge Plan document.*
