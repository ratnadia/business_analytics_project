# DATA INVENTORY: INBOUND TOURISM AND HOSPITALITY IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Audit Date:** September 2026  
**Author:** Business Analytics Research Team  

---

## 1. Overview of Project Assets

The project workspace contains a diverse collection of structured tabular data, official Ministry of Tourism (Government of India) statistical publications, and existing analytical scripts. This inventory documents every asset, its structural properties, data lineage, granularity, tourism measures, and analytical suitability.

```
Inbound_Tourism_Hospitality/
├── archive/
│   ├── q1.csv
│   ├── q2.csv
│   ├── q3.csv
│   └── q4.csv
├── archive (1)/
│   └── India-Tourism-Statistics-2021-Table-5.2.3.csv
├── data/
│   ├── metadata/
│   │   └── data_source_log.csv
│   └── raw/
│       ├── f05710f095a37efcd0b26fac71ff1949.pdf
│       ├── fta_monthly_manual.csv
│       ├── India Tourism Data Compendium 2025_1.pdf
│       ├── India Tourism Statistics 2023-English (1).pdf
│       ├── Tourism Statistics for year 2019_0.doc
│       ├── Tourism Statistics for year 2020.doc
│       ├── Tourism Statistics for year 2021.doc
│       ├── Tourism Statistics Report 2023.doc
│       └── Tourism-Statistics-for-year-2022.doc
├── documentation/
├── scripts/
│   └── 00_setup.R
├── 00_setup.R
├── 01_create_monthly_data.R
├── 01_load_data.R
└── Inbound_Tourism_Hospitality.Rproj
```

---

## 2. Structured Tabular Datasets

### 2.1 Dataset 1: `archive/q1.csv`
- **File Name:** `q1.csv`
- **File Path:** `archive/q1.csv`
- **Number of Rows:** 12
- **Number of Columns:** 42
- **Column Names:** `f1`, `f2`, `f3`, ..., `f41`, `y`
- **Data Types:** All columns are integer (`int64`)
- **First Few Records:**
  - Row 0: `f1=8338`, `f2=7933`, `f3=1463`, `f4=1932`, `f5=1426`, ..., `y=1108967`
  - Row 1: `f1=9582`, `f2=9107`, `f3=1699`, `f4=2182`, `f5=1634`, ..., `y=1267443`
  - Row 2: `f1=11178`, `f2=10658`, `f3=1955`, `f4=2635`, `f5=2033`, ..., `y=1632324`
- **Missing Values:** 0 null values across all cells.
- **Duplicate Rows:** 0 duplicate rows.
- **Date/Year Range:** 2005 to 2016 (12 annual rows representing Quarter 1 of each year).
- **Geographic Scope:** National (India inbound).
- **Country Information:** Features `f1` through `f41` represent aggregated arrivals from unmapped source markets/entry ports. No explicit country names provided in column headers.
- **Tourism Measures Available:** Foreign Tourist Arrivals (FTAs) for Quarter 1 (`y`).
- **Monthly Data:** No (Quarterly: Jan–Mar).
- **Yearly Data:** Yes (one Q1 observation per year from 2005 to 2016).
- **Country-wise Data:** Feature columns `f1`..`f41` are anonymized; country mapping not declared.
- **State-wise Data:** No.
- **Hospitality Information:** No.
- **Potential Use in Project:** Benchmarking long-term historical quarterly seasonality and validating Q1 arrival shares against official MoT archives.

---

### 2.2 Dataset 2: `archive/q2.csv`
- **File Name:** `q2.csv`
- **File Path:** `archive/q2.csv`
- **Number of Rows:** 12
- **Number of Columns:** 42
- **Column Names:** `f1`, `f2`, `f3`, ..., `f41`, `y`
- **Data Types:** All columns are integer (`int64`)
- **First Few Records:**
  - Row 0: `f1=8641`, `f2=7608`, `f3=1517`, `f4=1994`, `f5=1480`, ..., `y=721024`
  - Row 1: `f1=9877`, `f2=8812`, `f3=1721`, `f4=2320`, `f5=1740`, ..., `y=853856`
  - Row 2: `f1=11592`, `f2=10343`, `f3=2021`, `f4=2691`, `f5=2050`, ..., `y=934997`
- **Missing Values:** 0 null values.
- **Duplicate Rows:** 0 duplicate rows.
- **Date/Year Range:** 2005 to 2016 (Quarter 2 of each year).
- **Geographic Scope:** National (India inbound).
- **Country Information:** Unmapped features `f1` through `f41`.
- **Tourism Measures Available:** Foreign Tourist Arrivals (FTAs) for Quarter 2 (`y`).
- **Monthly Data:** No (Quarterly: Apr–Jun).
- **Yearly Data:** Yes (2005–2016).
- **Country-wise Data:** Anonymized features.
- **State-wise Data:** No.
- **Hospitality Information:** No.
- **Potential Use in Project:** Historical analysis of Q2 seasonal trough.

---

### 2.3 Dataset 3: `archive/q3.csv`
- **File Name:** `q3.csv`
- **File Path:** `archive/q3.csv`
- **Number of Rows:** 12
- **Number of Columns:** 42
- **Column Names:** `f1`, `f2`, `f3`, ..., `f41`, `y`
- **Data Types:** All columns are integer (`int64`)
- **First Few Records:**
  - Row 0: `f1=8861`, `f2=7670`, `f3=1582`, `f4=2030`, `f5=1516`, ..., `y=838583`
  - Row 1: `f1=10411`, `f2=8965`, `f3=1788`, `f4=2427`, `f5=1845`, ..., `y=929458`
  - Row 2: `f1=11942`, `f2=10337`, `f3=2071`, `f4=2781`, `f5=2118`, ..., `y=1062034`
- **Missing Values:** 0 null values.
- **Duplicate Rows:** 0 duplicate rows.
- **Date/Year Range:** 2005 to 2016 (Quarter 3 of each year).
- **Geographic Scope:** National (India inbound).
- **Country Information:** Unmapped features `f1` through `f41`.
- **Tourism Measures Available:** Foreign Tourist Arrivals (FTAs) for Quarter 3 (`y`).
- **Monthly Data:** No (Quarterly: Jul–Sep).
- **Yearly Data:** Yes (2005–2016).
- **Country-wise Data:** Anonymized features.
- **State-wise Data:** No.
- **Hospitality Information:** No.
- **Potential Use in Project:** Historical analysis of Q3 monsoon/summer recovery quarter.

---

### 2.4 Dataset 4: `archive/q4.csv`
- **File Name:** `q4.csv`
- **File Path:** `archive/q4.csv`
- **Number of Rows:** 12
- **Number of Columns:** 42
- **Column Names:** `f1`, `f2`, `f3`, ..., `f41`, `y`
- **Data Types:** All columns are integer (`int64`)
- **First Few Records:**
  - Row 0: `f1=9206`, `f2=8840`, `f3=1654`, `f4=2116`, `f5=1589`, ..., `y=1250037`
  - Row 1: `f1=10732`, `f2=10305`, `f3=1850`, `f4=2549`, `f5=1951`, ..., `y=1396410`
  - Row 2: `f1=12527`, `f2=11881`, `f3=2194`, `f4=2922`, `f5=2241`, ..., `y=1575266`
- **Missing Values:** 0 null values.
- **Duplicate Rows:** 0 duplicate rows.
- **Date/Year Range:** 2005 to 2016 (Quarter 4 of each year).
- **Geographic Scope:** National (India inbound).
- **Country Information:** Unmapped features `f1` through `f41`.
- **Tourism Measures Available:** Foreign Tourist Arrivals (FTAs) for Quarter 4 (`y`).
- **Monthly Data:** No (Quarterly: Oct–Dec).
- **Yearly Data:** Yes (2005–2016).
- **Country-wise Data:** Anonymized features.
- **State-wise Data:** No.
- **Hospitality Information:** No.
- **Potential Use in Project:** Historical analysis of Q4 peak winter tourism season. Combined with Q1–Q3, forms a continuous 48-quarter historical series (2005–2016).

---

### 2.5 Dataset 5: `archive (1)/India-Tourism-Statistics-2021-Table-5.2.3.csv`
- **File Name:** `India-Tourism-Statistics-2021-Table-5.2.3.csv`
- **File Path:** `archive (1)/India-Tourism-Statistics-2021-Table-5.2.3.csv`
- **Number of Rows:** 178
- **Number of Columns:** 8
- **Column Names:** `Circle`, `Name of the Monument `, `Domestic-2019-20`, `Foreign-2019-20`, `Domestic-2020-21`, `Foreign-2020-21`, `% Growth 2021-21/2019-20-Domestic`, `% Growth 2021-21/2019-20-Foreign`
- **Data Types:** `Circle` (text), `Name of the Monument ` (text), visitor counts (integer), growth rates (float)
- **First Few Records:**
  - Row 0: `Circle="Agra"`, `Name="Taj Mahal"`, `Domestic-2019-20=4462159`, `Foreign-2019-20=692422`, `Domestic-2020-21=1264846`, `Foreign-2020-21=9626`, `% Growth Foreign=-98.60%`
  - Row 1: `Circle="Agra"`, `Name="Agra Fort"`, `Domestic-2019-20=1661399`, `Foreign-2019-20=398233`, `Domestic-2020-21=393796`, `Foreign-2020-21=2909`, `% Growth Foreign=-99.27%`
- **Missing Values:** 1 missing value in `% Growth Domestic`, 2 missing values in `% Growth Foreign` (due to zero base).
- **Duplicate Rows:** 0 duplicates. Contains subtotal rows (`Total`) for each Archaeological Survey of India (ASI) circle and a grand total row.
- **Date/Year Range:** Fiscal years 2019–20 (Pre-COVID baseline) and 2020–21 (COVID collapse).
- **Geographic Scope:** Monument-level across 26 ASI Circles covering all major Indian states.
- **Country Information:** No breakdown by visitor nationality; visitors are categorized as Domestic vs. Foreign.
- **Tourism Measures Available:** Monument Visitors (ticketed entries) for Domestic and Foreign tourists.
- **Monthly Data:** No (Fiscal Year totals).
- **Yearly Data:** Yes (FY 2019-20 vs FY 2020-21).
- **Country-wise Data:** No.
- **State-wise Data:** Implicit via ASI administrative Circles (e.g., Agra, Delhi, Mumbai, Chennai, Bengaluru, Kolkata, Jaipur, Goa, Hyderabad).
- **Hospitality Information:** Highly relevant proxy for heritage tourism cluster footfall and destination-level demand shock.
- **Potential Use in Project:** Crucial for micro-level COVID impact analysis, spatial heritage concentration, and regional tourism disruption.

---

### 2.6 Dataset 6: `data/raw/fta_monthly_manual.csv`
- **File Name:** `fta_monthly_manual.csv`
- **File Path:** `data/raw/fta_monthly_manual.csv`
- **Number of Rows:** 60
- **Number of Columns:** 3
- **Column Names:** `year`, `month`, `tourist_arrivals`
- **Data Types:** `year` (int64), `month` (object/character), `tourist_arrivals` (int64)
- **First Few Records:**
  - `year=2019`, `month="January"`, `tourist_arrivals=1111040`
  - `year=2019`, `month="February"`, `tourist_arrivals=1090516`
  - `year=2019`, `month="March"`, `tourist_arrivals=978236`
- **Missing Values:** 0 null values.
- **Duplicate Rows:** 0 duplicate rows.
- **Date/Year Range:** 2019, 2021, 2022, 2023, 2024 (12 months per year = 60 months).
- **Geographic Scope:** National (Inbound India).
- **Country Information:** No (aggregate national FTAs).
- **Tourism Measures Available:** Monthly Foreign Tourist Arrivals (FTAs).
- **Monthly Data:** Yes.
- **Yearly Data:** Aggregates to annual totals (2019: 10,930,355; 2021: 1,527,114; 2022: 6,437,467; 2023: 9,520,928; 2024: 9,951,722).
- **Country-wise Data:** No.
- **State-wise Data:** No.
- **Hospitality Information:** Directly serves as national hospitality demand volume index.
- **Potential Use in Project:** Core time series for seasonality, COVID recovery tracking, and statistical forecasting.  
  *Note:* Year 2020 was initially omitted due to pandemic flight restrictions. As established during inspection, official 2020 monthly data exists in MoT Table 2.3.1 and will be integrated into the cleaned interim pipeline to create an unbroken 72-month series.

---

### 2.7 Dataset 7: `data/metadata/data_source_log.csv`
- **File Name:** `data_source_log.csv`
- **File Path:** `data/metadata/data_source_log.csv`
- **Number of Rows:** 0 (initial schema template created by setup script)
- **Number of Columns:** 12
- **Column Names:** `source_id`, `source_name`, `organization`, `official_url`, `download_date`, `file_name`, `time_period`, `geographic_scope`, `variables`, `format`, `primary_use`, `notes`
- **Data Types:** Character/text.
- **Potential Use in Project:** Automated project governance and data provenance tracking.

---

## 3. Government of India Tourism Reports

### 3.1 Report 1: `Tourism Statistics for year 2019_0.doc`
- **File Name:** `Tourism Statistics for year 2019_0.doc`
- **File Path:** `data/raw/Tourism Statistics for year 2019_0.doc`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2020 (covering 2019).
- **Organization / Source:** Market Research Division, Ministry of Tourism, Government of India.
- **Time Period Covered:** 1981, 1991, 2001–2019 (Annual); 2017–2019 (Monthly).
- **Main Tourism Statistics Available:**
  - Table 1 (2.1.1): Annual FTAs, NRIs, ITAs (1981–2019). Total 2019 FTAs: 10.93 million (+3.5% YoY).
  - Table 3: Monthly FTAs 2017–2019.
  - Table 4 & 5: Country-wise Foreign Tourist Arrivals (arrivals, percentage share, rank) for top 80+ source markets.
  - Table 8: Quarterly distribution of FTAs (2001–2019).
  - Table 9: Mode of travel distribution (Air: 79.7%, Land: 19.3%, Sea: 1.0%).
  - Table 10: Port of entry distribution (Delhi: 28.3%, Mumbai: 15.3%, Haridaspur: 11.2%, Chennai: 6.7%).
  - Table 15: Purpose of visit (Business, Leisure, Medical, Indian Diaspora).
  - Table 16 & 17: Foreign Exchange Earnings (FEE) in INR and USD (2019: $30.06 Billion).
  - Table 35 & 36: Domestic and Foreign Tourist Visits to States/UTs.
  - Table 37 & 38: Centrally Protected Ticketed Monuments visits.
- **Monthly Statistics:** Yes (FTAs, NRIs, ITAs, FEE).
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes (Comprehensive 80+ countries).
- **State-wise Statistics:** Yes (DTVs and FTVs).
- **Hospitality Information:** Inbound demand volume and state-level foreign tourist visits.
- **Validation Feasibility:** Direct, highly reliable native Word tables.
- **Practical Extraction:** Practical via automated R / PowerShell scripts.

---

### 3.2 Report 2: `Tourism Statistics for year 2020.doc`
- **File Name:** `Tourism Statistics for year 2020.doc`
- **File Path:** `data/raw/Tourism Statistics for year 2020.doc`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2021 (covering 2020).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** 1981–2020 (Annual); 2018–2020 (Monthly).
- **Main Tourism Statistics Available:**
  - Table 2.1.1: Annual FTAs in 2020: 2.74 million (-74.9% YoY collapse due to COVID-19).
  - Monthly FTAs for 2020 documenting pre-lockdown (Jan: 1.12M, Feb: 1.02M, Mar: 0.33M) and lockdown collapse (Apr: 2,820, May: 3,640).
  - Repatriation arrivals (Vande Bharat Mission) and air bubble agreement arrivals.
  - State-wise DTV and FTV collapses.
- **Monthly Statistics:** Yes.
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes.
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Demand shock indicators.
- **Validation Feasibility:** Direct validation for 2020 pandemic collapse.

---

### 3.3 Report 3: `Tourism Statistics for year 2021.doc`
- **File Name:** `Tourism Statistics for year 2021.doc`
- **File Path:** `data/raw/Tourism Statistics for year 2021.doc`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2022 (covering 2021).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** 1981–2021 (Annual); 2019–2021 (Monthly).
- **Main Tourism Statistics Available:**
  - Table 2.1.1: Annual FTAs in 2021: 1.52 million (-44.5% over 2020).
  - Table 2.3.1 (Table 6): Official monthly breakdown for 2019, 2020, and 2021.
  - Table 5.2.3: Visitors to Centrally Protected Ticketed Monuments.
- **Monthly Statistics:** Yes (continuous monthly FTAs, NRIs, ITAs).
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes (shifts in source countries during travel bubble regimes: USA, Bangladesh, UK).
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Demand depression metrics.
- **Validation Feasibility:** Primary source for completing the 2020 monthly data gap.

---

### 3.4 Report 4: `Tourism-Statistics-for-year-2022.doc`
- **File Name:** `Tourism-Statistics-for-year-2022.doc`
- **File Path:** `data/raw/Tourism-Statistics-for-year-2022.doc`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2023 (covering 2022).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** 1981–2022 (Annual); 2020–2022 (Monthly).
- **Main Tourism Statistics Available:**
  - Table 2.1.1: Annual FTAs in 2022: 6.44 million (+321.5% YoY post-reopening surge).
  - Rebound of regular commercial international flights (March 27, 2022).
  - Top source countries in 2022: USA (21.8%), Bangladesh (19.8%), UK (10.0%), Australia (5.9%), Canada (4.5%).
- **Monthly Statistics:** Yes.
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes.
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Reopening surge metrics.
- **Validation Feasibility:** Complete official benchmarks for 2022 recovery.

---

### 3.5 Report 5: `Tourism Statistics Report 2023.doc`
- **File Name:** `Tourism Statistics Report 2023.doc`
- **File Path:** `data/raw/Tourism Statistics Report 2023.doc`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2024 (covering 2023).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** 1981–2023 (Annual); 2021–2023 (Monthly).
- **Main Tourism Statistics Available:**
  - Table 4 (2.1.1): Annual FTAs in 2023: 9.52 million (+47.9% YoY; reaching 87.1% of 2019 Pre-COVID peak).
  - Table 8: Top 15 Source Countries in 2022 and 2023 with exact arrivals, rankings, and percentage shares.
  - Table 9: Monthly FTAs for 2021, 2022, and 2023.
  - Table 10 & 11: Monthly NRIs and ITAs.
  - Table 14 & 15: Port-wise arrivals (Delhi: 31.9%, Mumbai: 14.5%, Haridaspur: 9.8%, Chennai: 6.3%, Bengaluru: 5.5%).
  - Table 18 & 19: Foreign Exchange Earnings (2023: $28.08 Billion).
- **Monthly Statistics:** Yes.
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes.
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Vital macro recovery benchmark.
- **Validation Feasibility:** Perfect ground-truth validation dataset for 2023.

---

### 3.6 Report 6: `India Tourism Statistics 2023-English (1).pdf`
- **File Name:** `India Tourism Statistics 2023-English (1).pdf`
- **File Path:** `data/raw/India Tourism Statistics 2023-English (1).pdf`
- **Report Year / Edition:** India Tourism Statistics 2023 (Full Annual Comprehensive Volume, 300+ pages).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** Historical time series up to 2022/2023.
- **Main Tourism Statistics Available:** Exhaustive chapters covering Inbound Tourism, Outbound Tourism, Domestic Tourism, State-wise Tourism, ASI Monuments, Approved Hotel Accommodations & Classification, Travel Trade, and Manpower.
- **Monthly Statistics:** Yes.
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes (100+ countries with age, sex, port, and purpose cross-tabulations).
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Contains national statistics on approved hotels and room inventory.
- **Validation Feasibility:** Exhaustive reference compendium.
- **Practical Extraction:** Large binary PDF with vector layout. Used as reference for official definitions and structural context.

---

### 3.7 Report 7: `India Tourism Data Compendium 2025_1.pdf`
- **File Name:** `India Tourism Data Compendium 2025_1.pdf`
- **File Path:** `data/raw/India Tourism Data Compendium 2025_1.pdf`
- **Report Year / Edition:** India Tourism Data Compendium 2025 (Published late 2024 / early 2025).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** Historical data up to 2024.
- **Main Tourism Statistics Available:** Comprehensive multi-decade statistical compendium summarizing inbound, domestic, foreign exchange, regional, and sector-wide tourism metrics.
- **Monthly Statistics:** Selected historical monthly series.
- **Annual Statistics:** Multi-decade annual series.
- **Country-wise Statistics:** Yes.
- **State-wise Statistics:** Yes.
- **Hospitality Information:** High-level hotel capacity metrics.
- **Validation Feasibility:** Broad macro trends and multi-year retrospective reconciliations.

---

### 3.8 Report 8: `f05710f095a37efcd0b26fac71ff1949.pdf`
- **File Name:** `f05710f095a37efcd0b26fac71ff1949.pdf`
- **File Path:** `data/raw/f05710f095a37efcd0b26fac71ff1949.pdf`
- **Report Year / Edition:** India Tourism Statistics at a Glance 2024 / 2025 (Provisional Estimates).
- **Organization / Source:** Ministry of Tourism, Government of India.
- **Time Period Covered:** 2001–2024 (Annual); 2024 (Monthly & Top Source Markets).
- **Main Tourism Statistics Available:**
  - Table 1.2.2: International Tourism Receipts (2001–2024).
  - Table 2.1.3: Top 15 Source Countries for FTAs in India (2019, 2023, and 2024 Provisional).
  - Table 2.1.6: Year-wise FTAs to India from Top Source Countries in 2024 (2001–2024).
  - Annual 2024 FTAs: 9.95 million (+4.5% over 2023; reaching 91.0% of 2019 Pre-COVID peak).
- **Monthly Statistics:** Yes (Provisional 2024 monthly FTAs).
- **Annual Statistics:** Yes.
- **Country-wise Statistics:** Yes (2024 rankings: Bangladesh, USA, UK, Australia, Canada, etc.).
- **State-wise Statistics:** Yes.
- **Hospitality Information:** Post-COVID macro recovery trajectory.
- **Validation Feasibility:** Ground-truth validation for 2024 monthly numbers and top country market shares.

---

## 4. Master Comparative Matrix: All Datasets & Reports

| Asset Identifier | Asset Type | File Format | Temporal Coverage | Frequency | Spatial Granularity | Core Tourism Measure | Hospitality Data | Analytical Role |
|---|---|---|---|---|---|---|---|---|
| `q1.csv` | Structured Tabular | CSV | 2005–2016 | Quarterly (Q1) | National | FTA (Q1 Total `y`) | No | Historical Q1 Seasonality Benchmark |
| `q2.csv` | Structured Tabular | CSV | 2005–2016 | Quarterly (Q2) | National | FTA (Q2 Total `y`) | No | Historical Q2 Seasonality Benchmark |
| `q3.csv` | Structured Tabular | CSV | 2005–2016 | Quarterly (Q3) | National | FTA (Q3 Total `y`) | No | Historical Q3 Seasonality Benchmark |
| `q4.csv` | Structured Tabular | CSV | 2005–2016 | Quarterly (Q4) | National | FTA (Q4 Total `y`) | No | Historical Q4 Seasonality Benchmark |
| `Table-5.2.3.csv` | Structured Tabular | CSV | 2019-20 to 2020-21 | Fiscal Year | 178 Monuments / 26 Circles | Ticketed Monument Visitors (Domestic & Foreign) | Proxy Demand | Spatial Heritage Disruption & COVID Shock |
| `fta_monthly_manual.csv` | Structured Tabular | CSV | 2019, 2021–2024 | Monthly | National | FTAs | Demand Driver | Core Monthly Series for Trends & Forecasts |
| `data_source_log.csv` | Structured Tabular | CSV | Metadata | Static | N/A | Project Governance | N/A | Data Provenance & Tracking |
| `Tourism Stats 2019 (.doc)` | Official Report | MS Word (OLE2) | 1981–2019 | Monthly / Annual | National / State / Port / Country | FTAs, NRIs, ITAs, FEE, DTVs, FTVs | Macro Demand | Pre-COVID Golden Standard Validation Baseline |
| `Tourism Stats 2020 (.doc)` | Official Report | MS Word (OLE2) | 1981–2020 | Monthly / Annual | National / State / Port / Country | FTAs, NRIs, ITAs, Air Bubbles | Demand Shock | COVID Outbreak Contraction Baseline |
| `Tourism Stats 2021 (.doc)` | Official Report | MS Word (OLE2) | 1981–2021 | Monthly / Annual | National / State / Port / Country | FTAs, NRIs, ITAs, Monuments | Demand Shock | Source for 2020 Monthly Time Series Completion |
| `Tourism Stats 2022 (.doc)` | Official Report | MS Word (OLE2) | 1981–2022 | Monthly / Annual | National / State / Port / Country | FTAs, NRIs, ITAs, Top Markets | Rebound Driver | Reopening & Recovery Phase Validation |
| `Tourism Stats Report 2023 (.doc)` | Official Report | MS Word (OLE2) | 1981–2023 | Monthly / Annual | National / State / Port / Country | FTAs, NRIs, ITAs, FEE, Top 15 Countries | Macro Demand | 2022–2023 Ground Truth & Country Validation |
| `Tourism Statistics 2023 (.pdf)` | Official Report | PDF | Multi-Decade | Annual | National / State / Port / Country | Comprehensive Official Book | Macro Capacity | Definitional Standards & Methodological Grounding |
| `Data Compendium 2025 (.pdf)` | Official Report | PDF | Multi-Decade | Annual | National / State / Regional | Multi-Decade Retrospective | Macro Trends | Longitudinal Historical Context |
| `f05710f095a3... (.pdf)` | Official Report | PDF | 2001–2024 | Monthly / Annual | National / Port / Country | 2024 FTAs, Top 15 Markets, Receipts | Macro Recovery | 2024 Full Year Ground Truth Validation |

---

## 5. Critical Data Definition Boundaries

To avoid methodological errors and flawed joins, the following official distinctions are strictly enforced across the project:

1. **Foreign Tourist Arrivals (FTAs) != International Tourist Arrivals (ITAs)**:
   $$\text{ITAs} = \text{FTAs} + \text{Arrivals of Non-Resident Indians (NRIs)}$$
   For example, in 2023: FTAs = 9.52M, NRIs = 9.38M, yielding ITAs = 18.89M. Combining FTAs and ITAs as a single variable would distort arrival figures by approximately 98%.

2. **Foreign Tourist Arrivals (FTAs) != Foreign Tourist Visits (FTVs)**:
   FTAs measure immigration border entries at ports of arrival. FTVs measure visits recorded by state tourism departments at state borders and hotels. A single tourist visiting Delhi, Rajasthan, and Uttar Pradesh generates 1 FTA but 3 FTVs. Nationally, FTVs exceed FTAs by a factor of 3 to 4.

3. **Domestic Tourist Visits (DTVs) != Inbound Tourism**:
   DTVs capture domestic travel by Indian residents (exceeding 1.7 billion annual visits in 2019). They represent local domestic demand and are analyzed separately from foreign inbound arrivals.

4. **Centrally Protected Ticketed Monuments Visitors != National Tourist Arrivals**:
   Ticketed monument entries represent site-specific visitor volume. They serve as a destination-level demand proxy but must never be merged directly with border immigration arrivals.

---
*End of Data Inventory document.*
