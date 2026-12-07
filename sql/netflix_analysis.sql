-- Netflix Content Analysis | SQL queries (SQLite; MySQL 8 / PostgreSQL need small syntax changes)
-- Setup (SQLite CLI):   .mode csv   then   .import --skip 1 data/netflix_clean.csv netflix_clean

CREATE TABLE netflix_clean (
  show_id TEXT PRIMARY KEY, type TEXT, title TEXT, director TEXT, cast TEXT, country TEXT,
  primary_country TEXT, date_added TEXT, year_added INTEGER, month_added INTEGER, release_year INTEGER,
  rating TEXT, rating_group TEXT, duration_value INTEGER, duration_unit TEXT, listed_in TEXT, primary_genre TEXT
);

-- Helper view: one row per title per genre (splits the comma-separated listed_in column)
CREATE VIEW netflix_genres AS
WITH RECURSIVE split(show_id, type, genre, rest) AS (
  SELECT show_id, type, '', listed_in || ',' FROM netflix_clean
  UNION ALL
  SELECT show_id, type, TRIM(SUBSTR(rest, 1, INSTR(rest, ',') - 1)), SUBSTR(rest, INSTR(rest, ',') + 1)
  FROM split WHERE rest <> ''
)
SELECT show_id, type, genre FROM split WHERE genre <> '';

-- Q1. Movies vs TV Shows
-- name: q1_content_split
SELECT type, COUNT(*) AS titles,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_catalog
FROM netflix_clean GROUP BY type;

-- Q2. Titles added per year, year-over-year growth and cumulative catalog size
-- name: q2_yearly_growth
WITH yearly AS (
  SELECT year_added, COUNT(*) AS titles_added FROM netflix_clean
  WHERE year_added IS NOT NULL GROUP BY year_added
)
SELECT year_added, titles_added,
       ROUND(100.0 * (titles_added - LAG(titles_added) OVER (ORDER BY year_added))
             / LAG(titles_added) OVER (ORDER BY year_added), 1) AS yoy_growth_pct,
       SUM(titles_added) OVER (ORDER BY year_added) AS cumulative_titles
FROM yearly ORDER BY year_added;

-- Q3. Top 10 producing countries (primary country) with share of catalog
-- name: q3_top_countries
SELECT primary_country, COUNT(*) AS titles,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM netflix_clean), 1) AS pct_of_catalog
FROM netflix_clean WHERE primary_country <> 'Unknown'
GROUP BY primary_country ORDER BY titles DESC LIMIT 10;

-- Q4. Top 10 genres
-- name: q4_top_genres
SELECT genre, COUNT(*) AS titles FROM netflix_genres
GROUP BY genre ORDER BY titles DESC LIMIT 10;

-- Q5. Top 3 genres within each content type (ROW_NUMBER window function)
-- name: q5_top_genres_by_type
SELECT type, genre, titles FROM (
  SELECT type, genre, COUNT(*) AS titles,
         ROW_NUMBER() OVER (PARTITION BY type ORDER BY COUNT(*) DESC) AS rnk
  FROM netflix_genres GROUP BY type, genre
) WHERE rnk <= 3;

-- Q6. Audience targeting by rating group
-- name: q6_rating_groups
SELECT rating_group, COUNT(*) AS titles,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_catalog
FROM netflix_clean GROUP BY rating_group ORDER BY titles DESC;

-- Q7. Movie length buckets and average runtime
-- name: q7_movie_length
SELECT CASE WHEN duration_value < 60 THEN '1. Under 60 min'
            WHEN duration_value < 90 THEN '2. 60-89 min'
            WHEN duration_value < 120 THEN '3. 90-119 min'
            WHEN duration_value < 150 THEN '4. 120-149 min'
            ELSE '5. 150+ min' END AS length_bucket,
       COUNT(*) AS movies, ROUND(AVG(duration_value), 1) AS avg_minutes
FROM netflix_clean WHERE duration_unit = 'min'
GROUP BY length_bucket ORDER BY length_bucket;

-- Q8. Share of TV shows with only one season
-- name: q8_one_season_shows
SELECT COUNT(*) AS tv_shows,
       SUM(CASE WHEN duration_value = 1 THEN 1 ELSE 0 END) AS one_season,
       ROUND(100.0 * SUM(CASE WHEN duration_value = 1 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_one_season
FROM netflix_clean WHERE duration_unit = 'Seasons';

-- Q9. Rank countries by content added in 2019 vs 2021 (shift in strategy)
-- name: q9_country_rank_shift
WITH c AS (
  SELECT primary_country,
         SUM(CASE WHEN year_added = 2019 THEN 1 ELSE 0 END) AS t2019,
         SUM(CASE WHEN year_added = 2021 THEN 1 ELSE 0 END) AS t2021
  FROM netflix_clean WHERE primary_country <> 'Unknown' GROUP BY primary_country
)
SELECT primary_country, t2019, t2021,
       RANK() OVER (ORDER BY t2019 DESC) AS rank_2019,
       RANK() OVER (ORDER BY t2021 DESC) AS rank_2021
FROM c ORDER BY t2021 DESC LIMIT 10;
