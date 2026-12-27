-- Practice | Test 2 | 2023

-- Task 1
-- For each skill, count distinct job titles and offers. Show the minimum, maximum and
-- rounded average skill values. Sort by title count and offer count, both descending.

SELECT s.name, COUNT(DISTINCT o.title) positions, COUNT(DISTINCT o.id) offers, MIN(s.value) min, MAX(s.value) max, ROUND(AVG(s.value)) average
FROM skill s JOIN offer o ON (s.offer_id = o.id)
GROUP BY s.name
ORDER BY 2 DESC, 3 DESC;

-- Task 2
-- Show positions with more than 20 distinct skills across employers. Include the count
-- and up to four examples. Sort by count descending, then title.

SELECT o.title, COUNT(DISTINCT s.name), (array_agg(DISTINCT s.name))[1:4] AS example_skill FROM offer o JOIN skill s ON (o.id = s.offer_id)
GROUP BY o.title
HAVING count(DISTINCT s.name) > 20
ORDER BY 2 DESC, 1;

-- Task 3
-- List companies with at least one offer requiring no skill containing SQL or database.
-- Ignore case and sort alphabetically.

SELECT DISTINCT name FROM company WHERE
company.id IN (
	SELECT DISTINCT o.company_id FROM offer o LEFT JOIN skill s ON (o.id = s.offer_id)
	GROUP BY o.company_id, o.id
	HAVING NOT COALESCE(BOOL_OR(s.name ILIKE '%SQL%' OR s.name ILIKE '%database%'), FALSE)
)
ORDER BY 1;

-- Task 4
-- List companies where none of the positions require a skill containing SQL or database.
-- Ignore case and sort alphabetically.

SELECT DISTINCT c.name FROM company c JOIN offer o ON (c.id = o.company_id)
WHERE NOT EXISTS(
SELECT skill.offer_id FROM skill JOIN offer o2 ON (o2.id = skill.offer_id)
WHERE o2.company_id = c.id AND (skill.name ILIKE '%sql%' OR skill.name ILIKE '%database%')
)
ORDER BY 1;

-- Task 5
-- Inferred from the draft. Explore Snowflake requirements in the ten cities with the most
-- offers. The final grouping and output are unclear.

-- Incomplete attempt preserved for reference.
/*
WITH top_cities AS(
SELECT city, COUNT(o.id) AS offers FROM company_branch cb JOIN company c ON (cb.company_id = c.id) JOIN offer o ON (o.company_id = c.id)
GROUP BY 1
ORDER BY 2 DESC
LIMIT 10),
sf_skill AS (
SELECT offer_id FROM skill
	WHERE name ILIKE '%Snowflake%'
)
SELECT tc.city, COUNT(s.name)
FROM top_cities tc JOIN company_branch cb ON (tc.city = cb.city) JOIN offer o ON (o.company_branch
*/
