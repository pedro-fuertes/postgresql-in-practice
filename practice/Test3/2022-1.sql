-- Practice | Test 3 | 2022 | Attempt 1

-- Task 1
-- Copy the orders structure into rejected. Add a Y/N customer flag c_monitored defaulting
-- to N. Block new orders from Russian customers in MACHINERY or AUTOMOBILE, save those
-- orders in rejected and flag the customers.

BEGIN;

CREATE TABLE rejected (LIKE orders INCLUDING ALL);

ALTER TABLE customer ADD COLUMN c_monitored char(1) DEFAULT 'N'
CHECK  (c_monitored = 'N' OR c_monitored = 'Y');

CREATE FUNCTION block_order() RETURNS TRIGGER AS $$
BEGIN
	IF EXISTS (
		SELECT c_custkey
		FROM customer JOIN nation ON (c_nationkey = n_nationkey)
		WHERE c_custkey = new.o_custkey  AND n_name = 'RUSSIA'
		AND (c_mktsegment = 'MACHINERY'
		OR c_mktsegment = 'AUTOMOBILE')
	)THEN

		INSERT INTO rejected VALUES (NEW.*);

		UPDATE customer
		SET c_monitored = 'Y'
		WHERE c_custkey = NEW.o_custkey;

		RETURN NULL;
	END IF;

	RETURN NEW;
END
$$ LANGUAGE plpgsql;

CREATE TRIGGER block
BEFORE INSERT ON orders
FOR EACH ROW EXECUTE FUNCTION block_order();

INSERT INTO orders
SELECT 999999999, 26, o_orderstatus, o_totalprice, o_orderdate,
       o_orderpriority, o_clerk, o_shippriority, o_comment
FROM orders
LIMIT 1;

SELECT c_custkey FROM customer JOIN nation ON (c_nationkey = n_nationkey)
WHERE n_name = 'RUSSIA'AND (c_mktsegment = 'MACHINERY'OR c_mktsegment = 'AUTOMOBILE');

ROLLBACK;

-- Task 2
-- Create a view of distinct supplier pairs that supplied the same part in one order.
-- Write related_with to find all directly or indirectly connected suppliers, excluding
-- the starting supplier.

BEGIN;

CREATE VIEW related AS
	SELECT DISTINCT l1.l_suppkey AS suppkey1, l2.l_suppkey AS suppkey2
	FROM lineitem l1 JOIN lineitem l2 ON (l1.l_orderkey = l2.l_orderkey)
	WHERE l1.l_partkey = l2.l_partkey AND l1.l_suppkey < l2.l_suppkey;

CREATE FUNCTION related_with(start_suppkey bigint) RETURNS SETOF bigint AS $$
	-- Traverse each pair in both directions. UNION removes repeated visits.
	WITH RECURSIVE edges(a, b) AS (

		SELECT suppkey1, suppkey2 FROM related
		UNION
		SELECT suppkey2, suppkey1 FROM related
	),
	recursivo(suppkey) AS (

		SELECT b FROM edges
		WHERE a = start_suppkey

		UNION

		SELECT e.b
		FROM recursivo r JOIN edges e ON (r.suppkey = e.a)
	)
SELECT suppkey
FROM recursivo
WHERE suppkey != start_suppkey;
$$ LANGUAGE SQL;

SELECT * FROM related_with(15);

ROLLBACK;
