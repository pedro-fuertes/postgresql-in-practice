-- Practice | Test 1 | 2024

-- Task 1
-- List the cities where Siepomaga.pl advertises jobs, in alphabetical order.

SELECT DISTINCT city FROM offer JOIN company ON offer.company_id = company.id
WHERE name = 'Siepomaga.pl'
ORDER BY city;

-- Task 2
-- List Warsaw employers and positions requiring a skill containing Kotlin in any letter
-- case with a value below 5. Sort by company, then title.

SELECT c.name, o.title FROM company c JOIN offer o ON (c.id=o.company_id) JOIN skill s ON (o.id = s.offer_id)
WHERE o.city = 'Warszawa' AND s.name ILIKE '%Kotlin%' AND s.value < 5
ORDER BY 1, 2;

-- Task 3
-- List distinct company names with no remote offers, in alphabetical order.

SELECT DISTINCT c.name FROM company c JOIN offer o ON (c.id = o.company_id)
WHERE o.remote = FALSE
EXCEPT
SELECT DISTINCT c.name FROM company c JOIN offer o ON (c.id = o.company_id)
WHERE o.remote = TRUE
ORDER BY 1;

-- Task 4
-- For PLN B2B offers published on 1 September 2023 with a positive lower bound, show
-- company, title, experience, salary bounds, their difference and that difference as a
-- percentage of the lower bound. Round both calculations, remove duplicates and sort by
-- percentage, then company.

SELECT DISTINCT c.name, o.title, o.experience_level, e.salary_from, e.salary_to, round(e.salary_to - e.salary_from) difference, round(((e.salary_to - e.salary_from)/salary_from)*100) percentage FROM company c JOIN offer o ON (c.id = o.company_id) JOIN employment_details e ON (e.offer_id = o.id)
WHERE e.type ILIKE '%b2b%' AND EXTRACT(YEAR FROM o.published_at) = '2023' AND EXTRACT(MONTH FROM o.published_at) = '09' AND EXTRACT(DAY FROM o.published_at) = '01' AND e.currency = 'pln' AND e.salary_from>0
ORDER BY 7, 1;

-- Task 5
-- Create salaries_abroad from the structure of employment_details. Include equivalent
-- primary and foreign keys and a text country_code.

CREATE TABLE salaries_abroad(LIKE employment_details);
ALTER TABLE salaries_abroad ADD column country_code text;
ALTER TABLE salaries_abroad ADD PRIMARY KEY (offer_id, type);
ALTER TABLE salaries_abroad ADD FOREIGN KEY (offer_id) REFERENCES  offer(id);

-- Task 6
-- Copy employment details for jobs outside Poland into salaries_abroad with the country
-- code.

INSERT INTO salaries_abroad
	SELECT e.*, o.country_code FROM employment_details e JOIN offer o ON (e.offer_id = o.id)
	WHERE country_code!= 'PL';
