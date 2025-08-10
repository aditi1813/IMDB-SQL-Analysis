USE imdb;

SELECT 'movies' AS table_name, COUNT(*) AS number_of_rows FROM movies
UNION ALL
SELECT 'genre' AS table_name, COUNT(*) FROM genre
UNION ALL
SELECT 'ratings' AS table_name, COUNT(*) FROM ratings
UNION ALL
SELECT 'names' AS table_name, COUNT(*) FROM names
UNION ALL
SELECT 'director_mapping' AS table_name, COUNT(*) FROM director_mapping
UNION ALL
SELECT 'role_mapping' AS table_name, COUNT(*) FROM role_mapping;

SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS null_in_id,
    SUM(CASE WHEN title IS NULL THEN 1 ELSE 0 END) AS null_in_title,
    SUM(CASE WHEN year IS NULL THEN 1 ELSE 0 END) AS null_in_year,
    SUM(CASE WHEN date_published IS NULL THEN 1 ELSE 0 END) AS null_in_date_published,
    SUM(CASE WHEN duration IS NULL THEN 1 ELSE 0 END) AS null_in_duration,
    SUM(CASE WHEN country IS NULL THEN 1 ELSE 0 END) AS null_in_country,
    SUM(CASE WHEN worlwide_gross_income IS NULL THEN 1 ELSE 0 END) AS null_in_worlwide_gross_income,
    SUM(CASE WHEN languages IS NULL THEN 1 ELSE 0 END) AS null_in_languages,
    SUM(CASE WHEN production_company IS NULL THEN 1 ELSE 0 END) AS null_in_production_company
FROM movies;

SELECT year, COUNT(id) AS number_of_movies
FROM movies
GROUP BY year
ORDER BY year;
SELECT
    MONTHNAME(STR_TO_DATE(date_published, '%d-%m-%Y')) AS month_name,
    COUNT(id) AS number_of_movies
FROM movies
GROUP BY MONTH(STR_TO_DATE(date_published, '%d-%m-%Y')), MONTHNAME(STR_TO_DATE(date_published, '%d-%m-%Y'))
ORDER BY MONTH(STR_TO_DATE(date_published, '%d-%m-%Y'));

SELECT COUNT(id) AS movies_in_2019
FROM movies
WHERE (country = 'USA' OR country = 'India') AND year = 2019;

SELECT DISTINCT genre FROM genre;

SELECT
    genre,
    COUNT(movie_id) AS movie_count
FROM
    genre
GROUP BY
    genre
ORDER BY
    movie_count DESC
LIMIT 1;
-- Find the rank of the 'thriller' genre
WITH GenreRank AS (
    SELECT 
        genre, 
        COUNT(movie_id) as movie_count,
        RANK() OVER (ORDER BY COUNT(movie_id) DESC) as genre_rank
    FROM genre
    GROUP BY genre
)
SELECT * FROM GenreRank 
WHERE genre = 'Thriller';


SELECT COUNT(*) AS single_genre_movies_count
FROM (
    SELECT movie_id
    FROM genre
    GROUP BY movie_id
    HAVING COUNT(genre) = 1
) AS single_genre_movies;

SELECT m.title, g.genre
FROM movies AS m
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE m.year = 2017
  AND MONTH(m.date_published) = 3
  AND m.country = 'USA'
  AND r.total_votes > 1000;

SELECT m.title, g.genre, r.avg_rating
FROM movies AS m
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE m.title LIKE 'The%' AND r.avg_rating > 8;

SELECT
    SUM(CASE WHEN id IS NULL THEN 1 ELSE 0 END) AS null_in_id,
    SUM(CASE WHEN name IS NULL THEN 1 ELSE 0 END) AS null_in_name,
    SUM(CASE WHEN height IS NULL THEN 1 ELSE 0 END) AS null_in_height,
    SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS null_in_date_of_birth,
    SUM(CASE WHEN known_for_movies IS NULL THEN 1 ELSE 0 END) AS null_in_known_for_movies
FROM names;

WITH TopGenres AS (
    SELECT genre
    FROM genre
    GROUP BY genre
    ORDER BY COUNT(movie_id) DESC
    LIMIT 3
)
SELECT
    n.name AS director_name,
    COUNT(DISTINCT m.id) AS movie_count
FROM names AS n
JOIN director_mapping AS dm ON n.id = dm.name_id
JOIN movies AS m ON dm.movie_id = m.id
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE g.genre IN (SELECT genre FROM TopGenres) AND r.avg_rating > 8
GROUP BY director_name
ORDER BY movie_count DESC
LIMIT 3;

SELECT
    n.name AS actor_name,
    COUNT(m.id) AS movie_count
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN movies AS m ON rm.movie_id = m.id
JOIN ratings AS r ON m.id = r.movie_id
WHERE rm.category = 'actor' AND r.median_rating >= 8
GROUP BY actor_name
ORDER BY movie_count DESC
LIMIT 2;

SELECT
    m.production_company,
    SUM(r.total_votes) AS total_votes_received
FROM movies AS m
JOIN ratings AS r ON m.id = r.movie_id
WHERE m.production_company IS NOT NULL AND m.production_company != ''
GROUP BY m.production_company
ORDER BY total_votes_received DESC
LIMIT 3;

SELECT
    n.name AS actor_name,
    AVG(r.avg_rating) AS average_rating,
    RANK() OVER (ORDER BY AVG(r.avg_rating) DESC) AS actor_rank
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN ratings AS r ON rm.movie_id = r.movie_id
JOIN movies AS m ON rm.movie_id = m.id
WHERE rm.category = 'actor' AND m.country = 'India'
GROUP BY n.name
HAVING COUNT(m.id) >= 5;

SELECT
    n.name AS actress_name,
    AVG(r.avg_rating) AS average_rating
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN ratings AS r ON rm.movie_id = r.movie_id
JOIN movies AS m ON rm.movie_id = m.id
WHERE rm.category = 'actress' AND m.languages LIKE '%Hindi%' AND m.country = 'India'
GROUP BY n.name
ORDER BY average_rating DESC
LIMIT 5;

SELECT
    m.title,
    r.avg_rating,
    CASE
        WHEN r.avg_rating >= 8.0 THEN 'Super Hit'
        WHEN r.avg_rating >= 7.0 AND r.avg_rating < 8.0 THEN 'Hit'
        WHEN r.avg_rating >= 5.0 AND r.avg_rating < 7.0 THEN 'Average'
        ELSE 'Flop'
    END AS rating_category
FROM movies AS m
JOIN genre AS g ON m.id = g.movie_id
JOIN ratings AS r ON m.id = r.movie_id
WHERE g.genre = 'Thriller';

WITH GenreYearlyDuration AS (
    SELECT
        g.genre,
        m.year,
        AVG(m.duration) AS avg_duration
    FROM movies AS m
    JOIN genre AS g ON m.id = g.movie_id
    GROUP BY g.genre, m.year
)
SELECT
    genre,
    year,
    avg_duration,
    SUM(avg_duration) OVER (PARTITION BY genre ORDER BY year) AS running_total_duration,
    AVG(avg_duration) OVER (PARTITION BY genre ORDER BY year ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS moving_avg_duration
FROM GenreYearlyDuration;

WITH TopGenres AS (
    SELECT genre
    FROM genre
    GROUP BY genre
    ORDER BY COUNT(movie_id) DESC
    LIMIT 3
),
RankedMovies AS (
    SELECT
        m.title,
        g.genre,
        m.year,
        m.worlwide_gross_income,
        CAST(REPLACE(TRIM(LEADING '$ ' FROM worlwide_gross_income), ',', '') AS UNSIGNED) AS income_numeric,
        ROW_NUMBER() OVER (PARTITION BY m.year ORDER BY CAST(REPLACE(TRIM(LEADING '$ ' FROM worlwide_gross_income), ',', '') AS UNSIGNED) DESC) AS rank_in_year
    FROM movies AS m
    JOIN genre AS g ON m.id = g.movie_id
    WHERE g.genre IN (SELECT genre FROM TopGenres)
      AND m.worlwide_gross_income IS NOT NULL
      AND m.worlwide_gross_income != ''
)
SELECT title, genre, year, worlwide_gross_income
FROM RankedMovies
WHERE rank_in_year <= 5;

SELECT
    m.production_company,
    COUNT(m.id) AS hit_movie_count
FROM movies AS m
JOIN ratings AS r ON m.id = r.movie_id
WHERE
    m.production_company IS NOT NULL
    AND POSITION(',' IN m.languages) > 0
    AND r.avg_rating > 8
GROUP BY m.production_company
ORDER BY hit_movie_count DESC
LIMIT 2;

SELECT
    n.name AS actress_name,
    COUNT(m.id) AS super_hit_count
FROM names AS n
JOIN role_mapping AS rm ON n.id = rm.name_id
JOIN movies AS m ON rm.movie_id = m.id
JOIN ratings AS r ON m.id = r.movie_id
JOIN genre AS g ON m.id = g.movie_id
WHERE
    rm.category = 'actress'
    AND r.avg_rating > 8
    AND g.genre = 'Drama'
GROUP BY n.name
ORDER BY super_hit_count DESC
LIMIT 3;

WITH TopDirectors AS (
    SELECT
        dm.name_id,
        COUNT(dm.movie_id) AS movie_count
    FROM director_mapping dm
    GROUP BY dm.name_id
    ORDER BY movie_count DESC
    LIMIT 9
),
DirectorMovieDates AS (
    SELECT
        dm.name_id,
        m.date_published,
        LEAD(m.date_published, 1) OVER (PARTITION BY dm.name_id ORDER BY m.date_published) AS next_movie_date
    FROM director_mapping dm
    JOIN movies m ON dm.movie_id = m.id
    WHERE dm.name_id IN (SELECT name_id FROM TopDirectors)
),
InterMovieDuration AS (
    SELECT
        name_id,
        AVG(DATEDIFF(next_movie_date, date_published)) AS avg_inter_movie_days
    FROM DirectorMovieDates
    WHERE next_movie_date IS NOT NULL
    GROUP BY name_id
)
SELECT
    n.name AS director_name,
    td.movie_count,
    AVG(r.avg_rating) AS average_rating,
    MIN(r.avg_rating) AS min_rating,
    MAX(r.avg_rating) AS max_rating,
    SUM(r.total_votes) AS total_votes,
    imd.avg_inter_movie_days
FROM TopDirectors td
JOIN names n ON td.name_id = n.id
JOIN director_mapping dm ON td.name_id = dm.name_id
JOIN ratings r ON dm.movie_id = r.movie_id
LEFT JOIN InterMovieDuration imd ON td.name_id = imd.name_id
GROUP BY n.name, td.movie_count, imd.avg_inter_movie_days
ORDER BY td.movie_count DESC;
