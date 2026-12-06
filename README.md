# 🏠 Airbnb Los Angeles EDA with Python & SQL: Pricing, Availability, Reviews & Host Insights

**End-to-End Data Analytics Project | Python • SQL Server • T-SQL • Pandas • Power BI (planned)**

![Python](https://img.shields.io/badge/Python-3.12-3776AB?logo=python&logoColor=white)
![pandas](https://img.shields.io/badge/pandas-Data%20Cleaning-150458?logo=pandas&logoColor=white)
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927?logo=microsoftsqlserver&logoColor=white)
![EDA](https://img.shields.io/badge/Analysis-EDA-blue)
![Power BI](https://img.shields.io/badge/Power%20BI-Planned-F2C811?logo=powerbi&logoColor=black)
![Status](https://img.shields.io/badge/Status-Python%20%2B%20SQL%20Complete-brightgreen)

An end-to-end **Airbnb data analysis** of Los Angeles, California, using Inside Airbnb open data (listings, calendar, reviews and neighbourhoods). The project profiles and cleans four source datasets in Python, loads them into SQL Server, and uses SQL to explore listing supply, pricing, guest ratings, calendar availability, amenities and host structure.

**Keywords:** Airbnb Los Angeles EDA, Airbnb Los Angeles data analysis, Airbnb Python SQL project, Airbnb market analysis, Inside Airbnb dataset, Airbnb pricing analysis, Airbnb availability analysis, Airbnb reviews analysis, host analysis, SQL Server data analysis, T-SQL, Python pandas data cleaning, exploratory data analysis (EDA), business analytics portfolio project.

> **Scope note:** this is a descriptive exploratory analysis of a single data snapshot. The data has no booking, occupancy or revenue records, so the project does not predict bookings or claim causation.

---

## 📊 Project at a Glance

| 🏠 Listings | 📅 Calendar rows | ⭐ Reviews | 💲 Median price | 👥 Listings held by hosts with 11+ listings |
|:---:|:---:|:---:|:---:|:---:|
| **43,751** | **16,035,198** | **1,856,294** | **$223.67** | **~25.8%** |

> Average nightly price is **$383.40**, well above the **$223.67** median. Premium listings pull the average up, so this project reports both.

---

## 📌 Table of Contents

- [Project at a Glance](#-project-at-a-glance)
- [Project Overview](#-project-overview)
- [Business Questions](#-business-questions)
- [Data Source](#-data-source)
- [Technology Stack](#-technology-stack)
- [Project Workflow](#-project-workflow)
- [Data Cleaning and Quality Checks](#-data-cleaning-and-quality-checks)
- [SQL Analysis](#-sql-analysis)
- [SQL Output Screenshots](#-sql-output-screenshots)
- [Key Findings](#-key-findings)
- [Recommendations](#-recommendations)
- [Limitations](#-limitations)
- [Project Status](#-project-status)
- [Project Structure](#-project-structure)
- [How to Run](#-how-to-run)
- [Skills Demonstrated](#-skills-demonstrated)
- [Author](#-author)

---

## 📖 Project Overview

Hosts and property managers operate in a market where listing supply, nightly prices, guest ratings and availability differ by neighbourhood and property type. This project builds a structured, validated dataset and uses SQL to benchmark those differences.

| Detail | Description |
|---|---|
| Project type | Business analytics and descriptive exploratory data analysis (EDA) |
| Geography | Los Angeles, California, USA |
| Dataset snapshot | Inside Airbnb, 15 June 2026 |
| Calendar coverage | 15 June 2026 – 22 June 2027 |
| Review coverage | 26 May 2009 – 22 June 2026 |
| Database | SQL Server Express 2022 (`Airbnb`) |

Performance is assessed using available proxies: listing count, price, review activity, guest rating and calendar availability. These are **not** direct measures of revenue, booking conversion or occupancy.

---

## ❓ Business Questions

| No. | Business Question |
|---|---|
| 01 | Which neighbourhoods and property types have the strongest listing performance? |
| 02 | How do pricing, reviews and availability vary across neighbourhoods? |
| 03 | Which listing characteristics are associated with higher prices and better guest ratings? |

---

## 🌐 Data Source

**Inside Airbnb — Get the Data:** https://insideairbnb.com/get-the-data/

| Source file | Rows | Columns | Purpose |
|---|---|---|---|
| `listings.csv` | 43,751 | 90 | Listing, host, property, price, rating and availability attributes |
| `calendar.csv` | 16,035,198 | 5 | Listing-date availability and minimum/maximum nights |
| `reviews.csv` | 1,856,294 | 6 | Individual guest reviews and dates |
| `neighbourhoods.csv` | 270 | 2 | Neighbourhood reference list |
| `neighbourhoods.geojson` | — | — | Neighbourhood boundaries (optional, for mapping) |

**Attribution:** Data source: Inside Airbnb, Los Angeles, snapshot dated 15 June 2026. Accessed for educational and portfolio analysis. Inside Airbnb is the publisher of the data; the underlying listing content may remain subject to the rights of its owners and applicable terms. Raw data files are **not** included in this repository. Download them from the source above (see also [`Dataset/README.md`](Dataset/README.md)).

---

## 🛠 Technology Stack

| Technology | Application |
|---|---|
| Python 3.12 | Data profiling, validation and cleaning |
| pandas, NumPy | Data manipulation and numerical operations |
| Matplotlib | Exploratory visualisation |
| pyodbc (ODBC Driver 18) | Python–SQL Server connectivity |
| SQL Server Express 2022 | Relational database |
| SQL Server Management Studio (SSMS) | Database management and query development |
| T-SQL | Validation, aggregation and analysis |
| Power BI | Dashboard (next stage) |
| Git & GitHub | Version control and documentation |

---

## ⚙ Project Workflow

1. **Acquire** the Inside Airbnb Los Angeles snapshot and retain the original files unchanged.
2. **Profile and validate** each dataset in Python (row counts, missing values, duplicates, invalid values, key relationships).
3. **Clean** each dataset with safe type conversions and write processed CSV files. Raw files are never overwritten.
4. **Load** the processed files into SQL Server and verify row counts.
5. **Analyse** with SQL: market overview, pricing, availability, reviews and hosts.
6. **Report** findings with sample sizes and limitations. A Power BI dashboard is the next stage.

---

## 🧹 Data Cleaning and Quality Checks

### Listings (43,751 rows → 43,751 rows, 90 → 82 columns)

- Removed 12 completely empty columns.
- Converted price strings (e.g. `$67.22`) to numeric values. Missing prices were kept as `NULL`; no imputation was applied.
- Converted date fields to datetime and preserved missing values.
- Created flags for price outliers, high bed count, high bathroom count and zero-bedroom listings.
- Retained high prices and high bed/bath counts because they may represent legitimate premium listings.

| Check | Result |
|---|---|
| Listing IDs | 43,751 unique, no missing, no duplicates |
| Missing price | 5,565 listings (12.72%), retained as missing |
| Missing guest rating | 11,257 listings (25.73%) |
| Missing bedrooms / beds / bathrooms | 9,572 / 6,631 / 7,761 |
| Price outliers (IQR upper fence ≈ $841.22) | 3,256 listings (7.44%), retained |

### Calendar (16,035,198 rows)

Processed in chunks of 500,000 rows. Converted `date` to datetime, `available` (t/f) to 1/0, and night limits to numeric.

| Check | Result |
|---|---|
| Missing values / invalid dates / invalid availability values | 0 / 0 / 0 |
| Duplicate listing-date keys | 0 |
| Rows belonging to listing IDs not in the listings table | 66,065 (retained) |

### Reviews (1,856,294 rows)

| Check | Result |
|---|---|
| Duplicate review IDs / invalid dates | 0 / 0 |
| Missing reviewer names / missing comments | 2 / 411 (preserved) |
| Rows belonging to listing IDs not in the listings table | 5,986 (retained) |

### Neighbourhoods (270 rows)

No missing values or duplicates. All 265 neighbourhood names in the listings match the reference table; 5 reference neighbourhoods have no listings in this snapshot.

---

## 🔍 SQL Analysis

| SQL file | Purpose |
|---|---|
| `Initial_DataCheck.sql` | Profiling, row counts, nulls, duplicates, relationship checks |
| `Listing_and_Market_Overview.sql` | Listing supply, property types, room types, neighbourhood overview |
| `Pricing_Analysis.sql` | Price distribution, price bands, neighbourhood and property pricing |
| `Availability_Analysis.sql` | Monthly, neighbourhood and listing-level availability |
| `Reviews_Analysis.sql` | Yearly review volume and rating distribution |
| `Host_Analysis.sql` | Host identity verification and portfolio concentration |
| `Main_ProblemSolutions_EDA.sql` | Comparisons mapped to the main business questions |

**Techniques used:** aggregate functions, `GROUP BY`, `CASE` bucketing, CTEs, `JOIN`s, `NULLIF`, `PERCENTILE_CONT`, `OPENJSON` with `CROSS APPLY` (to split the amenities field), and threshold filtering with `HAVING`.

**Example — monthly calendar availability**

```sql
SELECT YEAR(date) AS calendar_year,
       MONTH(date) AS calendar_month,
       COUNT(*) AS calendar_days,
       SUM(CASE WHEN available = 1 THEN 1 ELSE 0 END) AS available_days,
       ROUND(100.0 * SUM(CASE WHEN available = 1 THEN 1 ELSE 0 END)
             / NULLIF(COUNT(*), 0), 2) AS availability_pct
FROM dbo.calendar_cleaned
GROUP BY YEAR(date), MONTH(date)
ORDER BY calendar_year, calendar_month;
```

**Example — amenities and listing price**

```sql
WITH AmenityAnalysis AS (
    SELECT LTRIM(RTRIM(a.value)) AS amenity, l.price
    FROM dbo.listings_cleaned AS l
    CROSS APPLY OPENJSON(l.amenities) AS a
    WHERE l.price IS NOT NULL AND l.amenities IS NOT NULL
)
SELECT amenity, COUNT(*) AS total_listings,
       ROUND(AVG(price), 2) AS avg_price
FROM AmenityAnalysis
GROUP BY amenity
HAVING COUNT(*) >= 100
ORDER BY avg_price DESC;
```

---

## 📸 SQL Output Screenshots

Query results from SQL Server Management Studio (SSMS), run on the `Airbnb` database.

**Price bands vs guest ratings** (6 price bands, listings with both price and rating)

![Price bands vs ratings](Screenshots/EDA3.png)

**Neighbourhood performance** (average price, median price and average rating, using `PERCENTILE_CONT` with `PARTITION BY`; 160 neighbourhood rows)

![Neighbourhood performance](Screenshots/EDA4.png)

**Amenities vs average listing price** (using `OPENJSON` with `CROSS APPLY`; 320 amenity rows)

![Amenities vs price](Screenshots/EDA2.png)

**Review volume bands vs ratings**

![Review bands vs ratings](Screenshots/EDA1.png)

---

## 💡 Key Findings

### 1. Listing mix and price profile

| Property type | Listings | Share |
|---|---|---|
| Entire home | 13,553 | 30.98% |
| Entire rental unit | 10,209 | 23.33% |
| Private room in home | 5,571 | 12.73% |
| Entire guesthouse | 2,926 | 6.69% |

- 38,186 listings have a price. Average nightly price is **$383.40** and the median is **$223.67**.
- The mean is well above the median, which shows a right-skewed distribution influenced by premium listings.

### 2. Neighbourhood comparison

Neighbourhoods with at least 30 listings that have both a price and a rating:

| Neighbourhood | Avg price | Median price | Listings | Avg rating |
|---|---|---|---|---|
| Bel-Air | $1,942.65 | $1,142.00 | 43 | 4.85 |
| Malibu | $1,548.07 | $935.39 | 270 | 4.84 |
| Hollywood Hills West | $1,155.51 | $847.67 | 374 | 4.87 |
| Venice | $465.85 | $319.34 | 930 | 4.84 |
| Silver Lake | $287.17 | $199.71 | 313 | 4.90 |
| Exposition Park | $75.93 | $48.98 | 302 | 4.33 |

### 3. Price bands and ratings

| Price band | Listings | Avg price | Avg rating |
|---|---|---|---|
| Under $100 | 5,214 | $69.88 | 4.69 |
| $100–199 | 7,550 | $144.84 | 4.78 |
| $200–299 | 5,185 | $247.50 | 4.80 |
| $300–499 | 5,569 | $384.75 | 4.81 |
| $500–999 | 3,485 | $673.75 | 4.83 |
| $1,000+ | 1,511 | $1,824.98 | 4.85 |

Average ratings rise gradually across price bands. This is an association, not evidence that higher prices cause higher ratings.

### 4. Availability

- Calendar availability was highest in **November 2026 (70.68%)** and lowest in the partial month of June 2026 (41.82%).
- Among neighbourhoods shown in the analysis, Exposition Park had the highest availability (77.26%) and Venice the lowest (53.86%).
- About **46.7%** of listings (20,425) fall in the "very high" availability category (270–365 available days).
- Availability is **not** occupancy. Unavailable dates may be booked or blocked by the host.

### 5. Reviews

- 2025 had the highest full-year review count: **329,633**. 2026 (180,268 through 22 June) is a partial year.
- Listings with more reviews have higher average ratings (4.71 for under 10 reviews up to 4.87 for 200+).

### 6. Amenities

Premium amenities appear among higher-priced listings (e.g. movie theater $1,809.57, private hot tub $1,077.91, private pool $1,062.60, ocean view $947.02). The comparison does not control for location, property type or size.

### 7. Hosts

| Host portfolio | Hosts | Listings |
|---|---|---|
| 1 listing | 15,287 | 15,287 |
| 2–5 listings | 4,682 | 12,525 |
| 6–10 listings | 622 | 4,659 |
| 11+ listings | 433 | 11,280 |

The 433 hosts with 11+ listings manage about **25.8%** of all listings. Listings with a verified host identity show a higher average rating (4.79 vs 4.68 for not verified), which is an association only.

---

## ✅ Recommendations

These are hypotheses for further investigation, not guaranteed outcomes.

1. Benchmark a listing against similar properties in the same neighbourhood and property type, not city-wide averages.
2. Use Silver Lake and Venice as comparison markets, since both combine large listing samples with strong average ratings.
3. Investigate lower-price segments with lower ratings by reviewing property condition, amenities and listing accuracy before changing prices.
4. Evaluate premium amenities in context, since location and size may explain part of the price difference.
5. Review pricing and minimum-night settings where availability is very high, without treating availability as proof of low demand.
6. Large hosts can benefit from consistent portfolio reporting by neighbourhood, property type, price band and rating.

---

## ⚠ Limitations

- No views, inquiries, confirmed bookings, cancellations or realised revenue in the data. Booking rate, conversion and revenue cannot be calculated.
- Unavailable calendar dates are not necessarily bookings. Reviews are not a complete record of stays.
- The data is a snapshot and may not reflect current market conditions.
- 5,565 listings have no price and 11,257 have no rating. Relevant analyses exclude these `NULL` values.
- High-price outliers were retained.
- Calendar and review rows with listing IDs not found in the listings table were retained but drop out of listing-joined analyses.
- Small neighbourhood and amenity samples can give unstable averages.
- All comparisons are descriptive associations, not causal findings, and apply only to Los Angeles.
- Several host fields (response rate, acceptance rate, host since) were completely empty and removed, so analyses based on them are not possible.

---

## 🚧 Project Status

| Deliverable | Status |
|---|---|
| Data acquisition and retention of raw files | ✅ Completed |
| Python profiling and cleaning (11 scripts) | ✅ Completed |
| SQL Server database, imports and validation | ✅ Completed |
| Listing, pricing, availability, review and host analysis | ✅ Completed |
| Power BI data model and dashboard | ⏳ Next stage |

---

## 📁 Project Structure

```
Airbnb/
│
├── Dataset/
│   ├── README.md          # data source, snapshot date and download steps
│   ├── Raw/               # original extracted source files (not committed)
│   └── Processed/         # cleaned CSV outputs (not committed)
│
├── Python/
│   ├── 01_sql_connection_test.py
│   ├── 02_dataset_profiling.py
│   ├── 03_dataset_validation.py
│   ├── 04_listing_validation.py
│   ├── 05_calendar_validation.py
│   ├── 06_reviews_validation.py
│   ├── 07_neighbourhood_validation.py
│   ├── 08_listings_cleaning.py
│   ├── 09_calendar_cleaning.py
│   ├── 10_reviews_cleaning.py
│   └── 11_neighbourhoods_cleaning.py
│
├── SQL/
│   ├── Initial_DataCheck.sql
│   ├── Listing_and_Market_Overview.sql
│   ├── Pricing_Analysis.sql
│   ├── Availability_Analysis.sql
│   ├── Reviews_Analysis.sql
│   ├── Host_Analysis.sql
│   └── Main_ProblemSolutions_EDA.sql
│
├── PowerBi/               # planned
├── Documentation/
└── README.md
```

---

## 🚀 How to Run

1. Clone the repository.
2. Install dependencies: `pip install pandas numpy matplotlib pyodbc`
3. Download the Los Angeles files from [Inside Airbnb](https://insideairbnb.com/get-the-data/) and place the extracted files in `Dataset/Raw/`.
4. Run the Python scripts in numeric order (validation, then cleaning) to create the files in `Dataset/Processed/`.
5. Install SQL Server and SSMS, create a database named `Airbnb`, and import the processed CSV files. Check that row counts match the table in the cleaning section.
6. Update the server name and file paths in the scripts for your own machine, and run the SQL files in the `SQL/` folder.

---

## 🧠 Skills Demonstrated

**Python:** data profiling, validation, cleaning, chunked processing of a 16M-row file, pandas, SQL connectivity with pyodbc

**SQL Server / T-SQL:** database loading and validation, joins, aggregations, CASE bucketing, CTEs, `OPENJSON` with `CROSS APPLY`

**Analytics:** KPI and metric analysis, price distribution and outlier handling, neighbourhood benchmarking, availability and review analysis, host concentration analysis, data-quality assessment, stating limitations and avoiding causal claims

---

## 👤 Author

**Karamveer Singh**
*Computer Science Graduate | Aspiring Data Analyst*

| | |
|---|---|
| 📧 **Email** | [karamveersingh0804@gmail.com](mailto:karamveersingh0804@gmail.com) |
| 💼 **LinkedIn** | [linkedin.com/in/kar4mveer](https://www.linkedin.com/in/kar4mveer/) |
| 🐙 **GitHub** | [github.com/kar4mveer](https://www.github.com/kar4mveer/) |

---

⭐ If you found this project useful, consider giving the repository a star.
