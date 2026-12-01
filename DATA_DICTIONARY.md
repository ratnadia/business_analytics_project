# DATA DICTIONARY: INBOUND TOURISM AND HOSPITALITY IN INDIA

**Project Title:** Inbound Tourism and Hospitality in India  
**Document:** Final Dataset Variable Definitions & Metadata  
**Author:** Business Analytics Research Team  

---

## 1. Overview of Final Analytical Datasets

The project provides four standardized, validated analytical datasets in `data/final/`:
1. `national_tourism_time_series.csv`: Monthly inbound tourism demand from 2019 to 2024 (72 continuous months).
2. `country_wise_tourism.csv`: Annual inbound arrivals and market shares for the top 15 origin countries (2019, 2022, 2023, 2024).
3. `monument_visitors_analysis.csv`: Domestic and foreign visitor volume across 144 centrally protected heritage monuments during Pre-COVID (FY19-20) and COVID (FY20-21).
4. `quarterly_tourism_historical.csv`: Historical quarterly inbound arrivals from 2005 to 2016 (48 quarters).

---

## 2. Data Dictionary: `national_tourism_time_series.csv`

| Variable Name | Description | Data Type | Source Dataset | Origin | Missing Treatment | Calculation Method |
|---|---|---|---|---|---|---|
| `date` | Calendar date representing first day of the observation month | Date (`YYYY-MM-01`) | Derived from Year & Month | Derived | None (100% complete) | `make_date(year, month_num, 1)` |
| `year` | Calendar Year | Integer | `fta_monthly_manual.csv` / MoT Table 2.3.1 | Original | None | Direct observation (2019 to 2024) |
| `quarter` | Calendar Quarter | Character (`Q1`, `Q2`, `Q3`, `Q4`) | Derived from Date | Derived | None | `paste0("Q", quarter(date))` |
| `month` | Full English month name | Character | `fta_monthly_manual.csv` / MoT Table 2.3.1 | Original | None | Standardized string (`January` to `December`) |
| `month_num` | Numerical month index | Integer (`1` to `12`) | Derived from Month | Derived | None | `match(month, month_levels)` |
| `tourist_arrivals` | Number of Foreign Tourist Arrivals (FTAs) | Integer | `fta_monthly_manual.csv` / MoT Table 2.3.1 | Original | None | Official immigration port arrival count |
| `yoy_growth` | Year-over-Year growth percentage | Numeric | Derived from `tourist_arrivals` | Derived | `NA` for first 12 months (2019) | `((arrivals_t - arrivals_{t-12}) / arrivals_{t-12}) * 100` |
| `mom_growth` | Month-over-Month growth percentage | Numeric | Derived from `tourist_arrivals` | Derived | `NA` for first month (Jan 2019) | `((arrivals_t - arrivals_{t-1}) / arrivals_{t-1}) * 100` |
| `recovery_pct_2019` | Recovery ratio relative to same month in 2019 | Numeric | Derived from `tourist_arrivals` | Derived | None (100% complete) | `(arrivals_t / arrivals_{2019, m}) * 100` |
| `trailing_12m_sum` | 12-month trailing moving sum of arrivals | Numeric | Derived from `tourist_arrivals` | Derived | `NA` for first 11 months | Rolling sum over 12-month window (`rollapply`) |
| `covid_period` | Structural macroeconomic phase | Character / Factor | Derived from Date | Derived | None | Categorized into `Pre-COVID Baseline`, `COVID Shock & Restrictions`, and `Post-COVID Recovery` |
| `is_peak_season` | High-season indicator (Nov, Dec, Jan, Feb) | Logical | Derived from Month | Derived | None | `month %in% c("November", "December", "January", "February")` |
| `is_summer_trough` | Low-season indicator (May, Jun) | Logical | Derived from Month | Derived | None | `month %in% c("May", "June")` |
| `measure` | Standardized tourism measure label | Character | Static definition | Derived | None | `"Foreign Tourist Arrivals (FTAs)"` |
| `source` | Official data origin | Character | Static definition | Derived | None | `"Ministry of Tourism, Government of India"` |

---

## 3. Data Dictionary: `country_wise_tourism.csv`

| Variable Name | Description | Data Type | Source Dataset | Origin | Missing Treatment | Calculation Method |
|---|---|---|---|---|---|---|
| `year` | Calendar Year (2019, 2022, 2023, 2024) | Integer | MoT Annual Reports / Provisional PDF | Original | None | Direct observation |
| `rank` | Source country rank within observation year | Integer (`1` to `15`) | MoT Tables | Original | None | Ranked by volume of arrivals |
| `country` | Standardized English country name | Character | MoT Tables | Derived | None | Standardized (e.g. `USA`, `UK`, `Russia`) |
| `macro_region` | Continental / geopolitical macro region | Character | Derived from Country | Derived | None | Classified into South Asia, North America, Western Europe, Southeast Asia, East Asia, etc. |
| `tourist_arrivals` | Annual Foreign Tourist Arrivals from origin nation | Integer | MoT Tables | Original | None | Official immigration country of nationality count |
| `market_share_pct` | Share of India's total national FTAs (%) | Numeric | MoT Tables | Original / Derived | None | `(country_arrivals / national_total_arrivals) * 100` |
| `measure` | Standardized tourism measure label | Character | Static definition | Derived | None | `"Foreign Tourist Arrivals (FTAs)"` |
| `source` | Official reporting agency | Character | Static definition | Derived | None | `"Ministry of Tourism, Government of India"` |

---

## 4. Data Dictionary: `monument_visitors_analysis.csv`

| Variable Name | Description | Data Type | Source Dataset | Origin | Missing Treatment | Calculation Method |
|---|---|---|---|---|---|---|
| `circle` | ASI Administrative Circle | Character | `Table-5.2.3.csv` | Original | None | Administrative territorial jurisdiction |
| `monument_name` | Official name of protected heritage monument | Character | `Table-5.2.3.csv` | Original | None | Site identifier (e.g., `Taj Mahal`, `Qutb Minar`) |
| `domestic_2019_20` | Ticketed domestic visitors in FY 2019-20 | Integer | `Table-5.2.3.csv` | Original | None | Turnstile ticket sales |
| `foreign_2019_20` | Ticketed foreign visitors in FY 2019-20 | Integer | `Table-5.2.3.csv` | Original | None | Turnstile ticket sales |
| `domestic_2020_21` | Ticketed domestic visitors in FY 2020-21 | Integer | `Table-5.2.3.csv` | Original | None | Turnstile ticket sales |
| `foreign_2020_21` | Ticketed foreign visitors in FY 2020-21 | Integer | `Table-5.2.3.csv` | Original | None | Turnstile ticket sales |
| `total_visitors_2019_20` | Combined domestic + foreign visitors (FY 2019-20) | Integer | Derived | Derived | None | `domestic_2019_20 + foreign_2019_20` |
| `total_visitors_2020_21` | Combined domestic + foreign visitors (FY 2020-21) | Integer | Derived | Derived | None | `domestic_2020_21 + foreign_2020_21` |
| `foreign_share_2019_20` | Foreign visitor percentage share in FY 2019-20 (%) | Numeric | Derived | Derived | Set to `0` if total is 0 | `(foreign_2019_20 / total_visitors_2019_20) * 100` |
| `foreign_share_2020_21` | Foreign visitor percentage share in FY 2020-21 (%) | Numeric | Derived | Derived | Set to `0` if total is 0 | `(foreign_2020_21 / total_visitors_2020_21) * 100` |
| `pct_foreign_drop` | Percent change in foreign visitors from FY20 to FY21 | Numeric | Derived | Derived | `NA` if baseline is 0 | `((foreign_2020_21 - foreign_2019_20) / foreign_2019_20) * 100` |
| `pct_domestic_drop` | Percent change in domestic visitors from FY20 to FY21 | Numeric | Derived | Derived | `NA` if baseline is 0 | `((domestic_2020_21 - domestic_2019_20) / domestic_2019_20) * 100` |

---

## 5. Data Dictionary: `quarterly_tourism_historical.csv`

| Variable Name | Description | Data Type | Source Dataset | Origin | Missing Treatment | Calculation Method |
|---|---|---|---|---|---|---|
| `date` | Calendar date of quarter start (`YYYY-01-01`, etc.) | Date | Derived from Year & Quarter | Derived | None | `make_date(year, start_month, 1)` |
| `year` | Calendar Year (2005 to 2016) | Integer | `q1.csv` to `q4.csv` | Original | None | Sequential year mapping |
| `quarter` | Calendar Quarter (`Q1`, `Q2`, `Q3`, `Q4`) | Character | Source file identifier | Original | None | Quadrant of calendar year |
| `tourist_arrivals` | Quarterly Foreign Tourist Arrivals | Integer | Target variable `y` | Original | None | Quarterly arrival sum |
| `yoy_growth` | Year-over-Year quarterly growth (%) | Numeric | Derived | Derived | `NA` for first 4 quarters (2005) | `((arrivals_t - arrivals_{t-4}) / arrivals_{t-4}) * 100` |
| `trailing_4q_sum` | 4-Quarter trailing sum (annual equivalent) | Numeric | Derived | Derived | `NA` for first 3 quarters | Rolling sum over 4 quarters |
| `measure` | Standardized tourism measure label | Character | Static definition | Derived | None | `"Foreign Tourist Arrivals (FTAs)"` |
| `source` | Official data source | Character | Static definition | Derived | None | `"Ministry of Tourism via Kaggle"` |

---
*End of Data Dictionary document.*
