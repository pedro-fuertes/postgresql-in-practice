-- Practice | Test 1 | 2025

-- Task 1
-- List distinct journal names and scores for 2021 articles whose IDs contain WMI. Sort by
-- score descending, then name.

SELECT DISTINCT fullname, score FROM journal JOIN article ON journal.id = journal_id
WHERE issue_date = '2021' AND article.id LIKE '%WMI%'
ORDER BY score DESC, fullname;

-- Second attempt
SELECT DISTINCT j.fullname, j.score FROM journal j JOIN article a ON (j.id=a.journal_id)
WHERE a.issue_date = 2021 AND a.id LIKE '%WMI%'
ORDER BY 2 DESC, 1;

-- Task 2
-- Find external authors of 200-point publications with at least one author from ZZOA.
-- Return distinct names, sorted by surname and then first name.

SELECT DISTINCT ea.first_name, ea.last_name FROM article_author ea JOIN article a ON (ea.article_id  = a.id) JOIN journal j ON (a.journal_id = j.id) JOIN article_author aa ON (aa.article_id = a.id)
WHERE ea.status= 'ZEWNETRZNY' AND j.score = '200' AND aa.unit = 'ZZOA'
ORDER by ea.last_name, ea.first_name;

-- Second attempt
SELECT DISTINCT ex.first_name, ex.last_name FROM article_author ex JOIN article a ON (a.id = ex.article_id) JOIN journal j ON (j.id = a.journal_id) JOIN article_author aa ON (aa.article_id = a.id)
WHERE ex.status = 'ZEWNETRZNY' AND j.score = 200 AND aa.unit = 'ZZOA'
ORDER BY 2, 1;

-- Task 3
-- Find July or August licences granted after the publication year. Skip missing dates.
-- Show article ID, licence date, publication year and days since 1 January of that year
-- as delay_in_days. Sort by delay and licence date descending, then ID ascending.

SELECT DISTINCT a.id, l.release_date, a.issue_date, (release_date - make_date(issue_date,01,01)) delay_in_days FROM article a JOIN licence l ON (l.id = a.id)
WHERE (to_char(l.release_date, 'MM') = '07' OR to_char(l.release_date, 'MM') = '08') AND l.release_date IS NOT NULL AND a.issue_date IS NOT NULL AND EXTRACT (year FROM l.release_date)> a.issue_date
ORDER BY 4 DESC, 2 DESC, 1;

-- Second attempt
SELECT a.id, l.release_date, a.issue_date, l.release_date - make_date(a.issue_date, 1,1) delay_in_days FROM article a JOIN licence l ON (a.id=l.id)
WHERE EXTRACT (YEAR FROM l.release_date) > a.issue_date AND (EXTRACT(MONTH FROM l.release_date) = '07' OR EXTRACT(MONTH FROM l.release_date) = '08') AND l.release_date IS NOT NULL AND a.issue_date IS NOT NULL
ORDER BY delay_in_days DESC, 2 DESC, 1;

-- Task 4
-- For each author ID, count distinct disciplines, units, statuses, first names, surnames
-- and articles. Sort descending by columns 6, 5, 4, 2, 3 and 7, then ascending by ID. Use
-- the first 18 rows to discuss the drawbacks of a separate author table.

SELECT uwr_id, count(DISTINCT discipline_id) disciplines, count(DISTINCT unit) units, count(DISTINCT status) status, count(DISTINCT first_name) first_names, count(DISTINCT last_name) last_names, count(DISTINCT article_id) articles FROM article_author
GROUP BY uwr_id
ORDER BY 6 DESC, 5 DESC, 4 DESC, 2 DESC, 3 DESC, 7 DESC, 1
LIMIT 18;

-- The same author ID can appear with different names, units, disciplines or statuses.
-- One row per author would lose those publication-specific values.

-- Second attempt
SELECT aa.uwr_id, count(DISTINCT aa.discipline_id) disciplines, count(DISTINCT aa.unit) units, count(DISTINCT aa.status) statuses, count(DISTINCT aa.first_name) first_names, count(DISTINCT aa.last_name) last_names, count(DISTINCT article_id) articles FROM article_author aa
GROUP BY 1
ORDER BY 6 DESC, 5 DESC, 4 DESC, 2 DESC, 3 DESC, 7 DESC, 1
LIMIT 18;

-- Task 5
-- List articles with no assigned author. Show ID, title and the faculty code extracted
-- from the ID as Faculty. Sort by faculty, then ID.

SELECT a.id, a.title, split_part(a.id, '_', 3) Faculty FROM article a LEFT JOIN article_author aa ON (a.id = aa.article_id)
WHERE aa.id IS NULL
ORDER BY 3, 1;

-- Second attempt
SELECT DISTINCT a.id, a.title, split_part(a.id, '_', 3) Faculty FROM article a LEFT JOIN article_author aa ON (a.id = aa.article_id)
WHERE aa.id IS NULL
ORDER BY Faculty, 1;
