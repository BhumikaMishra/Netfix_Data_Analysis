USE netflix_analysis_db;

-- 1. Count the number of Movies vs TV Shows
SELECT
    type,
    COUNT(*)
FROM netflix
GROUP BY type;

-- -----------------------------------------------------------------------------

-- 2. Find the most common rating for movies and TV shows
WITH RatingCounts AS (
    SELECT
        type,
        rating,
        COUNT(*) AS rating_count
    FROM netflix
    GROUP BY type, rating
),
RankedRatings AS (
    SELECT
        type,
        rating,
        rating_count,
        RANK() OVER (PARTITION BY type ORDER BY rating_count DESC) AS `rank`
    FROM RatingCounts
)
SELECT
    type,
    rating AS most_frequent_rating
FROM RankedRatings
WHERE `rank` = 1;

-- -----------------------------------------------------------------------------

-- 3. List all movies released in a specific year (e.g., 2020)
SELECT
    *
FROM netflix
WHERE release_year = 2020;

-- -----------------------------------------------------------------------------

-- 4. Find the top 5 countries with the most content on Netflix
SELECT
    country,
    COUNT(*) AS total_content
FROM (
    SELECT
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.country, ',', n.n), ',', -1)) AS country
    FROM netflix AS t1
    JOIN (
        SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    ) AS n
    ON CHAR_LENGTH(t1.country) - CHAR_LENGTH(REPLACE(t1.country, ',', '')) >= n.n - 1
) AS derived_table
WHERE country IS NOT NULL
GROUP BY country
ORDER BY total_content DESC
LIMIT 5;

-- -----------------------------------------------------------------------------

-- 5. Identify the longest movie
SELECT
    *
FROM netflix
WHERE type = 'Movie'
ORDER BY CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) DESC
LIMIT 1;

-- -----------------------------------------------------------------------------

-- 6. Find content added in the last 5 years
SELECT
    *
FROM netflix
WHERE STR_TO_DATE(date_added, '%M %e, %Y') >= DATE_SUB(CURRENT_DATE(), INTERVAL 5 YEAR);

-- -----------------------------------------------------------------------------

-- 7. Find all the movies/TV shows by director 'Rajiv Chilaka'
SELECT
    *
FROM netflix
WHERE director LIKE '%Rajiv Chilaka%';

-- -----------------------------------------------------------------------------

-- 8. List all TV shows with more than 5 seasons
SELECT
    *
FROM netflix
WHERE
    type = 'TV Show'
    AND CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED) > 5;

-- -----------------------------------------------------------------------------

-- 9. Count the number of content items in each genre
SELECT
    genre,
    COUNT(*) AS total_content
FROM (
    SELECT
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.listed_in, ',', n.n), ',', -1)) AS genre
    FROM netflix AS t1
    JOIN (
        SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    ) AS n
    ON CHAR_LENGTH(t1.listed_in) - CHAR_LENGTH(REPLACE(t1.listed_in, ',', '')) >= n.n - 1
) AS derived_table
WHERE genre IS NOT NULL
GROUP BY genre
ORDER BY total_content DESC;

-- -----------------------------------------------------------------------------

-- 10. Find each year and the average number of content releases by India on Netflix
SELECT
    country,
    release_year,
    COUNT(show_id) AS total_release,
    ROUND(
        CAST(COUNT(show_id) AS DECIMAL) / (SELECT COUNT(show_id) FROM netflix WHERE country = 'India') * 100,
        2
    ) AS avg_release
FROM netflix
WHERE country = 'India'
GROUP BY country, release_year
ORDER BY avg_release DESC
LIMIT 5;

-- -----------------------------------------------------------------------------

-- 11. List all movies that are documentaries
SELECT
    *
FROM netflix
WHERE listed_in LIKE '%Documentaries%';

-- -----------------------------------------------------------------------------

-- 12. Find all content without a director
SELECT
    *
FROM netflix
WHERE director IS NULL;

-- -----------------------------------------------------------------------------

-- 13. Find how many movies actor 'Salman Khan' appeared in the last 10 years
SELECT
    *
FROM netflix
WHERE
    cast LIKE '%Salman Khan%'
    AND release_year > YEAR(CURRENT_DATE()) - 10;

-- -----------------------------------------------------------------------------

-- 14. Find the top 10 actors who have appeared in the highest number of movies produced in India
SELECT
    actor,
    COUNT(*) AS total_movies
FROM (
    SELECT
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.cast, ',', n.n), ',', -1)) AS actor
    FROM netflix AS t1
    JOIN (
        SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10 UNION ALL SELECT 11 UNION ALL SELECT 12 UNION ALL SELECT 13 UNION ALL SELECT 14 UNION ALL SELECT 15 UNION ALL SELECT 16 UNION ALL SELECT 17 UNION ALL SELECT 18 UNION ALL SELECT 19 UNION ALL SELECT 20
    ) AS n
    ON CHAR_LENGTH(t1.cast) - CHAR_LENGTH(REPLACE(t1.cast, ',', '')) >= n.n - 1
    WHERE t1.country = 'India' AND TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.cast, ',', n.n), ',', -1)) IS NOT NULL
) AS derived_table
GROUP BY actor
ORDER BY total_movies DESC
LIMIT 10;

-- -----------------------------------------------------------------------------

-- 15. Categorize the content based on keywords
SELECT
    category,
    type,
    COUNT(*) AS content_count
FROM (
    SELECT
        *,
        CASE
            WHEN LOWER(description) LIKE '%kill%' OR LOWER(description) LIKE '%violence%' THEN 'Bad'
            ELSE 'Good'
        END AS category
    FROM netflix
) AS categorized_content
GROUP BY category, type
ORDER BY type;

-- 16. Count the number of content items added each month and year
SELECT
    YEAR(STR_TO_DATE(date_added, '%M %e, %Y')) AS `year`,
    MONTH(STR_TO_DATE(date_added, '%M %e, %Y')) AS `month`,
    COUNT(*) AS total_content_added
FROM
    netflix
WHERE
    date_added IS NOT NULL
GROUP BY
    `year`, `month`
ORDER BY
    `year`, `month`;
    
    -- 17.Find the most prolific directors in a specific genre by splitting the listed_in field
SELECT
    director_name,
    COUNT(*) AS total_content
FROM (
    SELECT
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.director, ',', n.n), ',', -1)) AS director_name
    FROM
        netflix AS t1
    JOIN (
        SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5
    ) AS n ON CHAR_LENGTH(t1.director) - CHAR_LENGTH(REPLACE(t1.director, ',', '')) >= n.n - 1
    WHERE
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(t1.director, ',', n.n), ',', -1)) IS NOT NULL
        AND listed_in LIKE '%Dramas%'
) AS derived_table
GROUP BY
    director_name
ORDER BY
    total_content DESC
LIMIT 10;

-- 18.Group content by decade to analyze long-term trends
SELECT
    CONCAT(FLOOR(release_year / 10) * 10, 's') AS decade,
    type,
    COUNT(*) AS total_content
FROM
    netflix
GROUP BY
    decade, type
ORDER BY
    decade, type;
    
    -- 19.Calculate the average duration of movies to see if it correlates with rating
SELECT
    rating,
    AVG(CAST(SUBSTRING_INDEX(duration, ' ', 1) AS UNSIGNED)) AS average_duration_minutes
FROM
    netflix
WHERE
    type = 'Movie'
    AND duration IS NOT NULL
GROUP BY
    rating
ORDER BY
    average_duration_minutes DESC;
    
    -- 20.Find the most frequent on-screen collaborations by performing a self-join
SELECT
    T1.actor AS actor1,
    T2.actor AS actor2,
    COUNT(*) AS shared_movies
FROM (
    SELECT
        show_id,
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(cast, ',', n.n), ',', -1)) AS actor
    FROM
        netflix AS t1
    JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) AS n
    ON CHAR_LENGTH(t1.cast) - CHAR_LENGTH(REPLACE(t1.cast, ',', '')) >= n.n - 1
    WHERE type = 'Movie' AND TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(cast, ',', n.n), ',', -1)) IS NOT NULL
) AS T1
JOIN (
    SELECT
        show_id,
        TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(cast, ',', n.n), ',', -1)) AS actor
    FROM
        netflix AS t1
    JOIN (SELECT 1 AS n UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4 UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9 UNION ALL SELECT 10) AS n
    ON CHAR_LENGTH(t1.cast) - CHAR_LENGTH(REPLACE(t1.cast, ',', '')) >= n.n - 1
    WHERE type = 'Movie' AND TRIM(SUBSTRING_INDEX(SUBSTRING_INDEX(cast, ',', n.n), ',', -1)) IS NOT NULL
) AS T2
ON T1.show_id = T2.show_id AND T1.actor < T2.actor
GROUP BY
    T1.actor, T2.actor
ORDER BY
    shared_movies DESC
LIMIT 5;