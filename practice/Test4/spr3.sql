-- Practice | Test 4 review | Revisiting Test 3 (2022) | See ../Test3/2022-1.sql

-- Task 1
-- Copy the orders structure into rejected. Add a Y/N customer flag c_monitored defaulting
-- to N. Block new orders from Russian customers in MACHINERY or AUTOMOBILE, save those
-- orders in rejected and flag the customers.

-- Incomplete attempt preserved for reference.
/*
BEGIN;
CREATE TABLE rejected (LIKE orders);

ALTER TABLE rejected ADD COLUMN c_monitored char CHECK (c_monitored = 'Y' OR c_monitored = 'N') DEFAULT 'N';

CREATE FUNCTION block_order() RETURNS trigger AS $$
DECLARE
is_russian bool;
is_industry bool;
BEGIN

	SELECT BOOL_OR(n_name = 'RUSSIA'), BOOL_OR(c_mktsegment = 'MACHINERY' OR c_mktsegment = 'AUTOMOBILE')
	INTO is_russian, is_industry
	FROM

RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER block_ord BEFORE INSERT ON orders
FOR EACH ROW EXECUTE FUNCTION block_order();

ROLLBACK;
*/
