-- Practice | Test 3 | 2024 | Attempt 1

-- Task 1
-- Create and refresh skill_offer_mat_view with integer counts of permanent and B2B offers
-- for each skill and city. Omit pairs with both counts zero.

CREATE MATERIALIZED VIEW skill_offer_mat_view (skill, city, permanent_offers, b2b_offers) AS

WITH permanentoffers AS (
SELECT DISTINCT o.id AS offers, o.city AS city
FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE ed.type = 'permanent'
),
b2boffers AS(
SELECT DISTINCT o.id AS offers, o.city AS city
FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE ed.type = 'b2b'
)

SELECT s.name AS skill, o.city AS city, COUNT(DISTINCT po.*)::int AS permanent_offers, COUNT(DISTINCT bo.*)::int AS b2b_offers
FROM skill s LEFT JOIN permanentoffers po ON (s.offer_id= po.offers)
LEFT JOIN b2boffers bo ON (s.offer_id = bo.offers)
LEFT JOIN offer o ON (o.id = s.offer_id)
GROUP BY s.name, o.city
HAVING  COUNT(DISTINCT po.*)>0 OR COUNT(DISTINCT bo.*)>0;

REFRESH MATERIALIZED VIEW skill_offer_mat_view;

-- Task 2
-- Create skill_offer_table with the same counts, keyed by skill and city. Populate it
-- from the current data.

CREATE TABLE skill_offer_table (LIKE skill_offer_mat_view INCLUDING ALL);

ALTER TABLE skill_offer_table ADD PRIMARY KEY (skill, city);

INSERT INTO skill_offer_table SELECT * FROM skill_offer_mat_view;

CREATE FUNCTION fill_table() RETURNS VOID AS $$
REFRESH MATERIALIZED VIEW skill_offer_mat_view;

TRUNCATE skill_offer_table;

INSERT INTO skill_offer_table SELECT * FROM skill_offer_mat_view;
$$ LANGUAGE sql;

SELECT fill_table();

-- Task 3
-- Maintain those counts with triggers on skill inserts, deletes and updates. The offer ID
-- never changes. Test each operation.

CREATE FUNCTION add_skill_offer() RETURNS TRIGGER AS $$
	DECLARE
	this_city text;
	is_permanent bool;
	is_b2b bool;
	BEGIN
	SELECT o.city, BOOL_OR(ed.type = 'permanent'), BOOL_OR(ed.type = 'b2b')
	INTO this_city, is_permanent, is_b2b
	FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
	WHERE o.id = NEW.offer_id
	GROUP BY o.city;

	IF (is_permanent OR is_b2b) IS NOT TRUE THEN
		return NEW;
	END IF;

	IF(NEW.name, this_city) IN (
		SELECT skill, city FROM skill_offer_table
	) THEN
		UPDATE skill_offer_table
		SET permanent_offers = permanent_offers + is_permanent::int,
		b2b_offers = b2b_offers + is_b2b::int
		WHERE skill = NEW.name AND city = this_city;
	ELSE
		INSERT INTO skill_offer_table (skill, city, permanent_offers, b2b_offers) VALUES
		(NEW.name, this_city, is_permanent::int, is_b2b::int);
	END IF;
	RETURN NEW;
	END
$$ LANGUAGE plpgsql;

CREATE TRIGGER add_after AFTER INSERT ON skill
FOR EACH ROW EXECUTE FUNCTION add_skill_offer();

CREATE FUNCTION delete_skill_offer() RETURNS TRIGGER AS $$
DECLARE
this_city text;
is_permanent bool;
is_b2b bool;
BEGIN
SELECT o.city, BOOL_OR(ed.type = 'permanent'), BOOL_OR(ed.type = 'b2b')
INTO this_city, is_permanent, is_b2b
FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE OLD.offer_id = o.id
GROUP BY o.city;

IF (is_permanent OR is_b2b) IS NOT TRUE THEN
	RETURN OLD;
END IF;

IF (is_permanent::int, is_b2b::int) = (
	SELECT permanent_offers, b2b_offers FROM skill_offer_table
	WHERE skill = OLD.name AND city = this_city
) THEN
	DELETE FROM skill_offer_table WHERE skill = OLD.name AND city = this_city;
ELSE
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers - is_permanent::int,
	b2b_offers = b2b_offers - is_b2b::int
	WHERE skill = OLD.name AND city = this_city;
END IF;
RETURN OLD;
END
$$LANGUAGE plpgsql;

CREATE TRIGGER eliminate_after AFTER DELETE ON skill
FOR EACH ROW EXECUTE FUNCTION delete_skill_offer();

-- A rename moves one offer between skill counts within the same city.
CREATE FUNCTION modify_skill_offer() RETURNS TRIGGER AS $$
DECLARE
this_city text;
is_permanent bool;
is_b2b bool;
BEGIN
SELECT o.city, BOOL_OR(ed.type = 'permanent'), BOOL_OR(ed.type = 'b2b')
INTO this_city, is_permanent, is_b2b
FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE NEW.offer_id = o.id
GROUP BY o.city;

IF (is_permanent OR is_b2b) IS NOT TRUE THEN
	RETURN NEW;
END IF;

IF(NEW.name, this_city) IN (
	SELECT skill, city FROM skill_offer_table
) THEN
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers + is_permanent::int,
	b2b_offers = b2b_offers + is_b2b::int
	WHERE skill = NEW.name AND city = this_city;
ELSE
	INSERT INTO skill_offer_table (skill, city, permanent_offers, b2b_offers) VALUES
	(NEW.name, this_city, is_permanent::int, is_b2b::int);
END IF;

IF (is_permanent::int, is_b2b::int) = (
	SELECT permanent_offers, b2b_offers FROM skill_offer_table
	WHERE skill = OLD.name AND city = this_city
) THEN
	DELETE FROM skill_offer_table WHERE skill = OLD.name AND city = this_city;
ELSE
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers - is_permanent::int,
	b2b_offers = b2b_offers - is_b2b::int
	WHERE skill = OLD.name AND city = this_city;
END IF;

RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER modify_after AFTER UPDATE ON skill
FOR EACH ROW
WHEN (NEW.name != OLD.name)
EXECUTE FUNCTION modify_skill_offer();
