# Netflix Content Analysis

An end-to-end data analysis of Netflix's catalog: **8,807 movies and TV shows**. The project covers data cleaning, SQL analysis, an Excel workbook with formula-driven KPIs, and an interactive dashboard.

**Live dashboard:** ` https://devkalaria228.github.io/Netflix-content-analysis/`

<img width="1303" height="740" alt="image" src="https://github.com/user-attachments/assets/58b5b4d2-256f-4f94-87d7-6df7164aead4" />
<img width="1300" height="848" alt="image" src="https://github.com/user-attachments/assets/1d68a564-9019-429b-ac3b-10e58c6db552" />


## Business questions
1. What is the split between Movies and TV Shows?
2. How has the number of titles added per year changed?
3. Which countries and genres dominate the catalog?
4. Which audiences does Netflix target (by maturity rating)?
5. How long are movies, and how many seasons do TV shows have?

## Tools used
SQL (SQLite) · Python (pandas) · Excel · JavaScript (Chart.js) for the dashboard

## Project structure
```
netflix-analysis/
├── README.md
├── Netflix_Content_Analysis.xlsx   # Cleaned data + formula-driven analysis sheets and charts
├── dashboard/index.html            # Interactive dashboard (open in a browser)
├── sql/netflix_analysis.sql        # 9 queries: CTEs, window functions, recursive CTE
└── data/
    ├── netflix_titles_raw.csv      # Original dataset
    └── netflix_clean.csv           # Cleaned dataset
```

## Data cleaning
- Trimmed whitespace and checked for duplicate `show_id` values (none found)
- Filled missing director (2,634), cast (825) and country (831) values with "Unknown"
- Converted `date_added` to a real date and created `year_added` and `month_added` (10 titles have no date)
- Fixed 3 rows where the duration had been entered in the rating column
- Split `duration` into a number and a unit (min / Seasons)
- Created `primary_country`, `primary_genre` and `rating_group` (Kids, Older Kids / Family, Teens, Adults)

## Key findings
- **Movies are 69.6%** of the catalog (6,131 titles) and TV shows 30.4% (2,676).
- **Content additions grew fast:** from 82 titles in 2015 to a peak of 2,016 in 2019, then 1,879 in 2020 and 1,498 in 2021 (the 2021 data is partial).
- **The US leads production** with 3,211 titles (36.5%), followed by India (1,008, 11.4%) and the UK (628, 7.1%).
- **International Movies (2,752) and Dramas (2,427)** are the most common genres.
- **Adults are the main audience:** 45.5% of titles are rated TV-MA, R or NC-17, and TV-MA alone is 36.4%.
- **Movies average 99.6 minutes**, and **67% of TV shows (1,793 of 2,676) have only one season**.

## SQL highlights
- `LAG()` for year-over-year growth and `SUM() OVER` for the cumulative catalog size
- `ROW_NUMBER() OVER (PARTITION BY ...)` for the top genres within each content type
- `RANK()` to compare country rankings in 2019 vs 2021
- A recursive CTE to split comma-separated genres into one row per genre

To run the queries in SQLite:
```
sqlite3 netflix.db
.read sql/netflix_analysis.sql
.mode csv
.import --skip 1 data/netflix_clean.csv netflix_clean
```
(Run the `CREATE TABLE` step first, then the import, then the queries.)

## Recommendations
1. Since additions slowed after 2019, content quality and local-language originals matter more than volume.
2. India, the UK and Japan/South Korea are already top producers, so continued investment in international content fits the data.
3. With two-thirds of shows ending after one season, retention of series is an area to examine.

## Limitations
- The dataset has no viewership or revenue numbers, so the analysis describes the catalog, not what people watch.
- Data covers titles added up to September 2021.
- Genre counts overlap because one title can have several genres.

## Data source
"Netflix Movies and TV Shows", a public dataset originally published on Kaggle.

## Run the dashboard
Open `dashboard/index.html` in a browser (internet needed to load Chart.js). To host it free: push the repo to GitHub, then **Settings > Pages > Deploy from branch > /dashboard**.
