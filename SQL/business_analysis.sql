-- Netflix Content Analysis: business queries (MySQL 8.0+)
USE netflix_db;
-- Tables: titles, title_countries, title_genres
-- Link: title_countries.show_id and title_genres.show_id -> titles.show_id
-- Country and genre are stored in separate tables because one title can have several of each.

-- Q1. What is the split between movies and TV shows?
SELECT type,
       COUNT(*) AS total_titles,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM titles), 1) AS pct_of_catalogue
FROM titles
GROUP BY type;

-- Q2. How many titles were added each year?
SELECT year_added, COUNT(*) AS titles_added
FROM titles
WHERE year_added > 0
GROUP BY year_added
ORDER BY year_added;

-- Q3. Which 10 countries have the most titles?
SELECT country, COUNT(*) AS titles
FROM title_countries
WHERE country <> 'Unknown'
GROUP BY country
ORDER BY titles DESC
LIMIT 10;

-- Q4. Which genres are most common, and are they movies or TV? (JOIN)
SELECT g.genre, t.type, COUNT(*) AS titles
FROM title_genres g
JOIN titles t ON t.show_id = g.show_id
GROUP BY g.genre, t.type
ORDER BY titles DESC
LIMIT 10;

-- Q5. How long are movies? (CASE WHEN length bands)
SELECT CASE WHEN duration_minutes < 60  THEN '1. Under 60 min'
            WHEN duration_minutes < 90  THEN '2. 60-89 min'
            WHEN duration_minutes < 120 THEN '3. 90-119 min'
            ELSE '4. 120+ min' END AS length_band,
       COUNT(*) AS movies,
       ROUND(AVG(duration_minutes), 1) AS avg_minutes
FROM titles
WHERE type = 'Movie'
GROUP BY length_band
ORDER BY length_band;

-- Q6. Which maturity ratings are most common?
SELECT rating,
       COUNT(*) AS titles,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM titles), 1) AS pct
FROM titles
GROUP BY rating
ORDER BY titles DESC
LIMIT 5;

-- Q7. United States vs India: movies and TV shows (JOIN)
SELECT c.country, t.type, COUNT(*) AS titles
FROM title_countries c
JOIN titles t ON t.show_id = c.show_id
WHERE c.country IN ('United States', 'India')
GROUP BY c.country, t.type
ORDER BY c.country, t.type;

-- Q8. Catalogue growth: yearly additions, running total and share (CTE + window functions)
WITH yearly AS (
    SELECT year_added AS yr, COUNT(*) AS n
    FROM titles
    WHERE year_added > 0
    GROUP BY year_added
)
SELECT yr,
       n,
       SUM(n) OVER (ORDER BY yr) AS cumulative_titles,
       ROUND(100.0 * n / SUM(n) OVER (), 1) AS pct_of_total
FROM yearly
ORDER BY yr;

-- Q9. Top 3 genres within each type (CTE + RANK window function)
WITH genre_counts AS (
    SELECT t.type, g.genre, COUNT(*) AS n
    FROM title_genres g
    JOIN titles t ON t.show_id = g.show_id
    GROUP BY t.type, g.genre
),
ranked AS (
    SELECT type, genre, n,
           RANK() OVER (PARTITION BY type ORDER BY n DESC) AS rnk
    FROM genre_counts
)
SELECT type, genre, n, rnk
FROM ranked
WHERE rnk <= 3
ORDER BY type, rnk;

-- Q10. What share of the catalogue is mature content (TV-MA, R, NC-17)?
SELECT ROUND(100.0 * SUM(CASE WHEN rating IN ('TV-MA', 'R', 'NC-17') THEN 1 ELSE 0 END) / COUNT(*), 1) AS mature_pct
FROM titles;

-- Q11. Which year added the most Indian titles? (JOIN + RANK)
WITH india AS (
    SELECT t.year_added AS yr, COUNT(*) AS n
    FROM title_countries c
    JOIN titles t ON t.show_id = c.show_id
    WHERE c.country = 'India' AND t.year_added > 0
    GROUP BY t.year_added
)
SELECT yr, n, RANK() OVER (ORDER BY n DESC) AS rank_in_india
FROM india
ORDER BY yr;

-- Q12. How recent is the catalogue?
SELECT ROUND(100.0 * SUM(CASE WHEN release_year >= 2015 THEN 1 ELSE 0 END) / COUNT(*), 1) AS pct_released_2015_plus,
       ROUND(AVG(content_age), 1) AS avg_content_age_years
FROM titles;
