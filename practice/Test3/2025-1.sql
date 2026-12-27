-- Practice | Test 3 | 2025 | Attempt 1

-- Task 1
-- Create author_UWr with text fields for UWr ID, discipline ID, first name, surname,
-- status and unit. Use the ID as the primary key and require a first name and status.

BEGIN;
CREATE TABLE author_UWr(
uwr_id text CONSTRAINT firstkey PRIMARY KEY,
discipline_id text,
first_name text NOT NULL,
last_name text,
status text NOT NULL,
unit text
);

-- Task 2
-- Clear the unit for article authors who have a unit but no UWr ID. Run the change in a
-- transaction and roll it back.

UPDATE article_author
SET unit = ''
WHERE unit IS NOT NULL AND uwr_id IS NULL;

-- Task 3
-- Require a non-null conference start date.

ALTER TABLE conference ALTER COLUMN startdate SET NOT NULL;

-- Task 4
-- In one insert, load each identified conference author from their latest conference by
-- start date. If several papers tie, keep any one record per author.

INSERT INTO author_UWr SELECT aa.uwr_id, aa.discipline_id, aa.first_name, aa.last_name, aa.status, aa.unit
FROM article_author aa JOIN article a ON (aa.article_id = a.id)
JOIN conference c ON (a.conference_id = c.id)
WHERE aa.uwr_id IS NOT NULL AND c.startdate = (
	SELECT MAX(c2.startdate)
	FROM article_author aa2 JOIN article a2 ON (aa2.article_id = a2.id)
	JOIN conference c2 ON (c2.id = a2.conference_id)
	WHERE aa2.uwr_id = aa.uwr_id
)
ON CONFLICT DO NOTHING;

-- Task 5
-- Keep author_UWr current as articles and authors arrive out of order. Use only
-- identified conference authors and accept dates at least as recent as their latest
-- conference. Test three different outcomes.

CREATE FUNCTION update_uwr() RETURNS TRIGGER AS $$

DECLARE
new_startdate date;
latest_startdate date;
BEGIN

IF NEW.uwr_id IS NULL THEN
	RETURN NEW;
END IF;

SELECT c.startdate INTO new_startdate
FROM article a JOIN conference c ON (a.conference_id = c.id) JOIN article_author aa ON (aa.article_id = a.id)
WHERE NEW.article_id = a.id;

IF new_startdate IS NULL THEN
	RETURN NEW;
END IF;

SELECT MAX(c.startdate)
INTO latest_startdate
FROM article a JOIN conference c ON (a.conference_id = c.id) JOIN article_author aa ON (aa.article_id = a.id)
WHERE NEW.uwr_id = aa.uwr_id;

IF new_startdate >= latest_startdate OR latest_startdate IS NULL THEN
INSERT INTO author_UWr VALUES (
NEW.uwr_id,
NEW.discipline_id,
NEW.first_name,
NEW.last_name,
NEW.status,
NEW.unit
) ON CONFLICT (uwr_id) DO UPDATE
SET discipline_id = NEW.discipline_id,
first_name = NEW.first_name,
last_name = NEW.last_name,
status = NEW.status,
unit = NEW.unit;
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_table AFTER INSERT ON article_author
FOR EACH ROW EXECUTE FUNCTION update_uwr();

-- A journal article leaves the author table unchanged.
INSERT INTO article_author (uwr_id, article_id, first_name, status) VALUES ('test1','UWr_Art_WBT_1607','test1','test1');

SELECT * FROM author_UWr WHERE uwr_id = 'test1';

-- An existing author gets updated.
INSERT INTO author_UWr (uwr_id, first_name, status) VALUES ('test2','wrong','wrong');
SELECT * FROM author_UWr WHERE uwr_id = 'test2';

INSERT INTO article_author (uwr_id, article_id, first_name, status) VALUES ('test2','UWr_Chap_WNB_2890','correct','correct');
SELECT * FROM author_UWr WHERE uwr_id = 'test2';

-- A new conference author gets inserted.
INSERT INTO article_author (uwr_id, article_id, first_name, status) VALUES ('test3','UWr_Chap_WNB_2890','test3','test3');
SELECT * FROM author_UWr WHERE uwr_id = 'test3';

ROLLBACK;
