-- Practice | Test 3 | 2024 | Attempt 2

-- Task 1
-- Create and refresh skill_offer_mat_view with integer counts of permanent and B2B offers
-- for each skill and city. Omit pairs with both counts zero.

CREATE MATERIALIZED VIEW skill_offer_mat_view AS
	WITH permanent_list AS (
	SELECT DISTINCT o.id AS offer
	FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
	WHERE ed.type = 'permanent'
	),
	b2b_list AS(
	SELECT DISTINCT o.id AS offer
	FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
	WHERE ed.type = 'b2b'
	)

	SELECT DISTINCT s.name AS skill, o.city AS city, COUNT(DISTINCT pl.*)::int AS permanent_offers
	, COUNT(DISTINCT bl.*)::int AS b2b_offers
	FROM skill s JOIN offer o ON (o.id = s.offer_id)
	LEFT JOIN permanent_list pl ON (o.id = pl.offer)
	LEFT JOIN b2b_list bl ON (o.id = bl.offer)
	GROUP BY s.name, o.city
	HAVING COUNT(DISTINCT pl.*)>0 Or COUNT(DISTINCT bl.*)>0;

REFRESH MATERIALIZED VIEW skill_offer_mat_view;

-- Task 2
-- Create skill_offer_table with the same counts, keyed by skill and city. Populate it
-- from the current data.

CREATE TABLE skill_offer_table (
skill text,
city text,
permanent_offers int,
b2b_offers int,
PRIMARY KEY (skill, city)
);

CREATE FUNCTION copy_skill_table() RETURNS void AS $$
REFRESH MATERIALIZED VIEW skill_offer_mat_view;

TRUNCATE skill_offer_table;

INSERT INTO skill_offer_table SELECT * FROM skill_offer_mat_view;

$$ LANGUAGE SQL;

SELECT copy_skill_table();

-- Task 3
-- Maintain those counts with triggers on skill inserts, deletes and updates. The offer ID
-- never changes. Test each operation.

CREATE FUNCTION add_to() RETURNS TRIGGER AS $$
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
	RETURN NEW;
END IF;

IF (new.name, this_city) IN (SELECT skill, city FROM skill_offer_table) THEN
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers + is_permanent::int,
	b2b_offers = b2b_offers + is_b2b::int
	WHERE skill = new.name AND city = this_city;
ELSE
	INSERT INTO skill_offer_table VALUES (NEW.name, this_city, is_permanent::int, is_b2b::int);
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER add_skill_table AFTER INSERT ON skill
FOR EACH ROW EXECUTE FUNCTION add_to();

CREATE FUNCTION delete_from() RETURNS TRIGGER AS $$
DECLARE
this_city text;
is_permanent bool;
is_b2b bool;
BEGIN
SELECT o.city, BOOL_OR(ed.type = 'permanent'), BOOL_OR(ed.type = 'b2b')
INTO this_city, is_permanent, is_b2b
FROM offer o JOIN employment_details ed ON (o.id = ed.offer_id)
WHERE o.id = old.offer_id
GROUP BY o.city;

IF (is_permanent OR is_b2b) IS NOT TRUE THEN
	RETURN OLD;
END IF;

IF (is_permanent::int, is_b2b::int) = (SELECT permanent_offers, b2b_offers FROM skill_offer_table WHERE city= this_city AND skill = OLD.name) THEN
	DELETE FROM skill_offer_table WHERE city = this_city AND skill = OLD.name;
ELSE
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers - is_permanent::int,
	b2b_offers = b2b_offers - is_b2b::int
	WHERE skill = OLD.name AND city = this_city;
END IF;
RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER delete_skill_table AFTER DELETE ON skill
FOR EACH ROW EXECUTE FUNCTION delete_from();

-- A rename moves one offer between skill counts within the same city.
CREATE FUNCTION update_skill() RETURNS TRIGGER AS $$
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
	RETURN NEW;
END IF;

IF (is_permanent::int, is_b2b::int) = (SELECT permanent_offers, b2b_offers FROM skill_offer_table WHERE city= this_city AND skill = OLD.name) THEN
	DELETE FROM skill_offer_table WHERE city = this_city AND skill = OLD.name;
ELSE
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers - is_permanent::int,
	b2b_offers = b2b_offers - is_b2b::int
	WHERE skill = OLD.name AND city = this_city;
END IF;

IF (new.name, this_city) IN (SELECT skill, city FROM skill_offer_table) THEN
	UPDATE skill_offer_table
	SET permanent_offers = permanent_offers + is_permanent::int,
	b2b_offers = b2b_offers + is_b2b::int
	WHERE skill = new.name AND city = this_city;
ELSE
	INSERT INTO skill_offer_table VALUES (NEW.name, this_city, is_permanent::int, is_b2b::int);
END IF;

RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_skill_table AFTER UPDATE ON skill
FOR EACH ROW
WHEN (NEW.name != OLD.name)
EXECUTE FUNCTION update_skill();
