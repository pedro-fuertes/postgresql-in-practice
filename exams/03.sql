-- SQL 3 | 30 April 2026 | Materialized view and trigger

-- Task 1
-- Return every part with its finalized sales total, including zero. Sum extended price ×
-- (1 − discount) × quantity for F lines. Most requests read all parts. Compare a
-- materialized view refreshed every minute with a trigger that keeps totals current.
-- Initialize both, time reads, updates and refreshes, and discuss the trade-off. New
-- lines start open and become immutable once finalized. Only the refresh command is
-- required.

-- Keep parts with no finalized sales by filtering in the join.
CREATE MATERIALIZED VIEW exercise_1 AS
SELECT DISTINCT p_partkey, COALESCE(SUM((l_extendedprice*(1 - l_discount) * l_quantity)),0) AS total_value
FROM part
LEFT JOIN lineitem ON (p_partkey = l_partkey) AND l_linestatus = 'F'
GROUP BY p_partkey;

-- Initialize the trigger table from the same totals.
CREATE TABLE part_values (
    p_partkey INTEGER PRIMARY KEY,
    total_value NUMERIC NOT NULL DEFAULT 0
);

INSERT INTO part_values SELECT * FROM exercise_1;

CREATE OR REPLACE FUNCTION value_update_table() RETURNS TRIGGER AS $$

BEGIN

-- Each line changes from open to finalized only once.
IF (NEW.l_linestatus = 'F' AND OLD.l_linestatus <> 'F') THEN
	UPDATE part_values
	SET total_value = total_value + (NEW.l_extendedprice*(1 - NEW.l_discount) * NEW.l_quantity)
	WHERE p_partkey = NEW.l_partkey;
END IF;
RETURN NEW;
END;$$ LANGUAGE plpgsql;

CREATE OR REPLACE TRIGGER value_update AFTER UPDATE ON lineitem
FOR EACH ROW EXECUTE FUNCTION value_update_table();

-- Read full part records with their totals in both cases.
EXPLAIN ANALYZE SELECT * FROM part JOIN exercise_1 USING (p_partkey);
EXPLAIN ANALYZE SELECT * FROM part JOIN part_values USING (p_partkey);

-- Order 99876 has one open line for part 5779 in the course data.
BEGIN;
EXPLAIN ANALYZE UPDATE lineitem SET l_linestatus = 'F'
WHERE l_orderkey = 99876;
ROLLBACK;

-- Repeat without the trigger. Rolling back also restores the trigger.
BEGIN;
DROP TRIGGER value_update ON lineitem;
EXPLAIN ANALYZE UPDATE lineitem SET l_linestatus = 'F'
WHERE l_orderkey = 99876;
ROLLBACK;

\timing on
REFRESH MATERIALIZED VIEW exercise_1;
\timing off
SELECT * FROM exercise_1 WHERE p_partkey = 5779;

-- In my original comparison, reading the stored totals alone took 5.308 ms
-- for the view and 4.509 ms for the table. The trigger took 0.986 ms of a
-- 9.269 ms update. I recorded 0.301 ms without it and 159.669 ms per refresh.
-- The trigger makes each change visible immediately. A minute between refreshes
-- keeps the update cheaper but leaves readers with potentially stale totals.
