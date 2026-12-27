-- Practice | Test 2 | 2024

-- Task 1
-- Inferred from the query. Count each company’s remote PLN offers, excluding companies
-- with permanent remote PLN offers. Show ID, name and count, ordered by count descending
-- and name.

WITH perm_comp AS(
SELECT DISTINCT c.id AS id FROM company c JOIN offer o ON (c.id = o.company_id)
JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE ed.type = 'permanent' AND o.remote AND ed.currency = 'pln'
),
rem_comp AS(
SELECT DISTINCT c.id AS id, c.name AS name, count(DISTINCT o.*) AS total FROM company c
JOIN offer o ON (c.id = o.company_id)
JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE o.remote AND ed.currency = 'pln'
GROUP BY c.id, c.name
)

SELECT rem_comp.id, rem_comp.name, rem_comp.total FROM rem_comp LEFT JOIN perm_comp ON (rem_comp.id = perm_comp.id)
WHERE perm_comp.id IS NULL
GROUP BY rem_comp.id, rem_comp.name, rem_comp.total
ORDER BY 3 DESC, 2;

-- Task 2
-- Inferred from the draft. Explore skills and starting salaries for permanent PLN jobs in
-- Wrocław with a positive lower bound. The final query does not use the filtered offers.

-- Incomplete attempt preserved for reference.
/*
WITH wro_offers AS (
SELECT DISTINCT o.id, ed.salary_from FROM
offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE o.city = 'Wrocław' AND ed.type = 'permanent' AND salary_from > 0 AND currency = 'pln'
)

SELECT DISTINCT s.name, ed.salary_from FROM
skill s JOIN offer o ON (o.id = s.offer_id)
JOIN employment_details ed ON (o.id = ed.offer_id)
GROUP BY s.name, ed.salary_from;
*/
