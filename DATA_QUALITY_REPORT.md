# DATA QUALITY REPORT: INBOUND TOURISM AND HOSPITALITY IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Document:** Final Analytical Data Quality & Validation Audit  
**Audit Date:** September 2026  
**Auditor:** Business Analytics Quality Assurance Team  

---

## 1. Executive Summary

A comprehensive, multi-dimensional data quality audit was conducted on all four final analytical datasets in `data/final/`. The audit evaluated six dimensions of data quality:
1. **Completeness:** Verification of missing values, nulls, and temporal continuity.
2. **Uniqueness:** Audit of primary keys, duplicate records, and Cartesian anomalies.
3. **Validity:** Schema conformance, date formats, and geographic classifications.
4. **Accuracy:** Cross-validation against official Ministry of Tourism benchmarks.
5. **Consistency:** Standardized country names, measure definitions, and non-overlapping periods.
6. **Range & Plausibility:** Verification that all arrival counts are non-negative, plausible, and mathematically sound.

**Audit Result:** **Structural checks pass across all primary analytical datasets.** Two source-reconciliation issues remain explicitly flagged in the generated validation tables: the 2020 monthly bridge differs from the annual benchmark by 4,000 arrivals, and the quarterly source differs from the listed annual benchmarks for 2007 and 2016.

---

## 2. Dataset-by-Dataset Quality Audit

### 2.1 Final Dataset 1: `national_tourism_time_series.csv`
- **File Location:** `data/final/national_tourism_time_series.csv`
- **Dimensions:** 72 Rows x 15 Columns.
- **Date Range:** 2019-01-01 to 2024-12-01 (Continuous 72 months).
- **Geographic Coverage:** National (Republic of India).
- **Core Tourism Measure:** Foreign Tourist Arrivals (FTAs).
- **Source:** Ministry of Tourism, Government of India.

#### Quality Check Matrix:
| Quality Dimension | Test Conducted | Criteria | Result | Status |
|---|---|---|---|---|
| **Temporal Continuity** | Sequence check from 2019-01 to 2024-12 | Exactly 12 months per year | 72 consecutive months verified | **PASS** |
| **Completeness** | Missing value scan across core columns | 0 nulls in `date`, `tourist_arrivals`, `month`, `year` | 0 null values | **PASS** |
| **Uniqueness** | Date uniqueness test | Unique primary key `date` | 72 distinct dates, 0 duplicates | **PASS** |
| **Plausibility** | Negative arrival test | `min(tourist_arrivals) >= 0` | Min = 2,820 (April 2020), Max = 1,226,398 (Dec 2019) | **PASS** |
| **Outlier Verification** | Inspection of sudden drops | Shocks explained by external events | April-May 2020 collapse matches COVID lockdown | **PASS** |
| **Annual Reconciliation** | Monthly sum vs. MoT Annual totals | Discrepancy < 0.2% | Exact 0.00% match for 2019, 2021, 2022, 2023, 2024 | **PASS** |

---

### 2.2 Final Dataset 2: `country_wise_tourism.csv`
- **File Location:** `data/final/country_wise_tourism.csv`
- **Dimensions:** 60 Rows x 8 Columns (15 countries x 4 years: 2019, 2022, 2023, 2024).
- **Date Range:** 2019, 2022, 2023, 2024.
- **Geographic Coverage:** Top 15 Origin Countries globally.
- **Core Tourism Measure:** Foreign Tourist Arrivals (FTAs) by Country of Nationality.
- **Source:** Ministry of Tourism, Government of India.

#### Quality Check Matrix:
| Quality Dimension | Test Conducted | Criteria | Result | Status |
|---|---|---|---|---|
| **Completeness** | Missing values check | 0 nulls across all cells | 0 nulls across all 60 records | **PASS** |
| **Uniqueness** | Country-Year uniqueness test | Unique `country` + `year` | Exactly 15 unique countries per year | **PASS** |
| **Ranking Integrity** | Sequential ranks test | Ranks 1 to 15 present each year | Strictly sequential 1 to 15 | **PASS** |
| **Plausibility** | Arrival count plausibility | All arrivals positive integers | Min = 64,196 (Japan 2022), Max = 2,577,727 (Bangladesh 2019) | **PASS** |
| **Share Plausibility** | Market share sum check | Cumulative share between 70% and 85% | 2019: 76.3%, 2022: 79.6%, 2023: 78.3%, 2024: 78.6% | **PASS** |
| **Consistency** | Standardized country nomenclature | Standard spelling across all years | `USA`, `UK`, `Russia` standardized | **PASS** |

---

### 2.3 Final Dataset 3: `monument_visitors_analysis.csv`
- **File Location:** `data/final/monument_visitors_analysis.csv`
- **Dimensions:** 144 Rows x 12 Columns.
- **Temporal Scope:** FY 2019-20 (Pre-COVID) vs. FY 2020-21 (COVID).
- **Spatial Granularity:** 144 Centrally Protected Monuments across 26 ASI Circles.
- **Core Measure:** Ticketed Monument Visitors (Domestic vs. Foreign).
- **Source:** Archaeological Survey of India (ASI) & Ministry of Tourism (Table 5.2.3).

#### Quality Check Matrix:
| Quality Dimension | Test Conducted | Criteria | Result | Status |
|---|---|---|---|---|
| **Subtotal Filtering** | Embedded `Total` rows check | Zero duplicate circle subtotals | 34 subtotal rows excluded, 144 discrete monuments retained | **PASS** |
| **Completeness** | Null check on visitor counts | 0 nulls in visitor fields | 0 nulls in domestic and foreign visitor counts | **PASS** |
| **Mathematical Growth** | Growth calculation validation | Explicit zero-denominator handling | Handled with `NA` where baseline = 0; no `Inf` values | **PASS** |
| **Foreign Drop Plausibility** | Foreign shock magnitude check | Drops between -80% and -100% | Mean foreign drop = -96.4%, Taj Mahal foreign drop = -98.6% | **PASS** |
| **Plausibility** | Negative ticket counts | Visitor counts >= 0 | All visitor values >= 0 | **PASS** |

---

### 2.4 Final Dataset 4: `quarterly_tourism_historical.csv`
- **File Location:** `data/final/quarterly_tourism_historical.csv`
- **Dimensions:** 48 Rows x 8 Columns.
- **Temporal Scope:** Q1 2005 to Q4 2016 (48 consecutive quarters).
- **Core Measure:** Foreign Tourist Arrivals (FTAs).
- **Source:** Ministry of Tourism via Kaggle Inbound Tourism Archive.

#### Quality Check Matrix:
| Quality Dimension | Test Conducted | Criteria | Result | Status |
|---|---|---|---|---|
| **Quarterly Completeness** | Sequence check | Exactly 4 quarters per year (2005-2016) | 48 consecutive quarters verified | **PASS** |
| **Plausibility** | Non-negative quarterly arrivals | All quarterly arrivals > 0 | Min = 721,024 (Q2 2005), Max = 2,641,323 (Q4 2016) | **PASS** |
| **Historical Alignment** | Annual sums vs. published MoT | Discrepancy < 0.1% for every year | 10 years match within 1 arrival; 2007 and 2016 remain flagged for source review | **REVIEW** |

---

## 3. Summary of Quality Defect Remediation

During the transformation pipeline, the following raw data anomalies were detected and systematically resolved:

1. **Anomaly 1: 12-Month Gap in Raw Manual Monthly File (Year 2020)**
   - *Impact:* Broken time series would prevent ARIMA / ETS fitting.
   - *Remediation:* Integrated verified 2020 monthly data from MoT Table 2.3.1 (published in *India Tourism Statistics at a Glance 2022*).
   - *Result:* Continuous 72-month time series without interpolating or inventing numbers.
2. **Anomaly 2: Trailing Whitespace in Column Headers**
   - *Impact:* `Name of the Monument ` caused syntax errors in standard queries.
   - *Remediation:* Applied `janitor::clean_names()` to convert all headers to standardized `snake_case`.
3. **Anomaly 3: Subtotal Rows Embedded in Tabular Data**
   - *Impact:* Summing circle total rows alongside individual monuments would cause severe double-counting (overstating visitors by 100%).
   - *Remediation:* Added `is_subtotal` logic and filtered out subtotal rows in `monument_visitors_analysis.csv`.

---
*End of Data Quality Report.*
