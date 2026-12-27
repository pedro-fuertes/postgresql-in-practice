-- Practice | Test 2 | 2025

-- Task 1
-- For each 200-point series, show ID, short name, minimum, maximum and average conference
-- duration in days and the number of conferences. Keep empty series with NULL durations.
-- Sort by count descending, then short name.

SELECT s.id, s.shortname, min(c.enddate-c.startdate), max(c.enddate-c.startdate), avg(c.enddate-c.startdate), count(DISTINCT c.id)
FROM series s LEFT JOIN conference c ON (s.id = c.series_id)
WHERE s.score = 200
GROUP BY s.id, s.shortname
ORDER BY 6 DESC, 2;

-- Task 2
-- For each non-null unit with at least ten 200-point journal or conference articles,
-- count distinct disciplines and articles, ignoring missing disciplines. Sort by articles
-- and disciplines descending, then unit.

SELECT aa.unit, count(DISTINCT aa.discipline_id) AS disciplines, count(DISTINCT a.id) AS articles
FROM article_author aa JOIN article a ON (aa.article_id = a.id)
LEFT JOIN journal j ON (a.journal_id = j.id)
LEFT JOIN conference c ON (a.conference_id = c.id)
LEFT JOIN series s ON (c.series_id = s.id)
WHERE aa.unit IS NOT NULL AND aa.discipline_id IS NOT NULL AND (j.score = 200 OR s.score = 200)
GROUP BY aa.unit
HAVING count(DISTINCT a.id) >= 10
ORDER BY 3 DESC, 2 DESC, 1;

-- Task 3
-- For each employee and unit with non-null IDs, show the article count and unit average
-- if the count exceeds that average. Sort by count divided by average descending, then
-- employee ID.

WITH

total AS (
SELECT aa.uwr_id, aa.unit, count(DISTINCT a.id) AS num_articles
FROM article_author aa JOIN article a ON (aa.article_id = a.id)
WHERE aa.unit IS NOT NULL AND aa.uwr_id IS NOT NULL
GROUP BY aa.uwr_id, aa.unit)

SELECT * FROM
( SELECT uwr_id, unit, num_articles, AVG(num_articles) OVER (PARTITION BY unit) AS average_art
FROM total
) t
WHERE num_articles > average_art
ORDER BY num_articles / average_art DESC, uwr_id;

-- Task 4
-- Find the ZTIBD employees with the most distinct UWr co-authors. Show all tied employee
-- IDs and counts, ordered by ID. Only authors with a UWr ID qualify.

-- Incomplete attempt preserved for reference.
/*
WITH
coauthors AS (
SELECT aa.uwr_id, count(DISTINCT aa2.uwr_id) AS total
FROM article_author aa JOIN article_author aa2 ON (aa.article_id = aa2.article_id)
WHERE  aa.uwr_id != aa2.uwr_id
GROUP BY aa.uwr_id)

SELECT aa.uwr_id, ca.total
FROM article_author a JOIN coauthors ca ON (a.uwr_id = ca.uwr_id)
WHERE unit = 'ZTIBD' AND MAX(
GROUP BY aa.uwr_id
*/
