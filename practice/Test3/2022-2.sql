-- Practice | Test 3 | 2022 | Attempt 2

-- Task 1
-- Copy the orders structure into rejected. Add a Y/N customer flag c_monitored defaulting
-- to N. Block new orders from Russian customers in MACHINERY or AUTOMOBILE, save those
-- orders in rejected and flag the customers.

BEGIN;
CREATE TABLE rejected (LIKE orders INCLUDING ALL);

ALTER TABLE customer ADD COLUMN c_monitored text CHECK (c_monitored = 'Y' OR c_monitored = 'N') DEFAULT 'N';

CREATE FUNCTION block_order() RETURNS TRIGGER AS $$
BEGIN
IF NEW.o_custkey IN (SELECT c_custkey FROM customer JOIN nation ON (c_nationkey = n_nationkey)
WHERE c_custkey = NEW.o_custkey AND n_name = 'RUSSIA' AND
(c_mktsegment = 'MACHINERY' OR c_mktsegment = 'AUTOMOBILE')) THEN

	INSERT INTO rejected VALUES (NEW.o_orderkey, NEW.o_custkey, NEW.o_orderstatus,
	NEW.o_totalprice, NEW.o_orderdate, NEW.o_orderpriority, NEW.o_clerk, NEW.o_shippriority,
	NEW.o_comment);

	UPDATE customer SET c_monitored = 'Y' WHERE c_custkey = NEW.o_custkey;

	return NULL;
END IF;

return NEW;

END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER blocking BEFORE INSERT ON orders FOR EACH ROW EXECUTE FUNCTION block_order();

-- Task 2
-- Create a view of distinct supplier pairs that supplied the same part in one order.
-- Write related_with to find all directly or indirectly connected suppliers, excluding
-- the starting supplier.

CREATE VIEW related AS
	SELECT DISTINCT l1.l_suppkey AS supp1, l2.l_suppkey AS supp2 FROM lineitem l1 JOIN lineitem l2 ON
	(l1.l_partkey = l2.l_partkey) AND (l1.l_orderkey = l2.l_orderkey) WHERE
	l1.l_suppkey > l2.l_suppkey;

CREATE FUNCTION related_with(start_supp bigint) RETURNS SETOF bigint AS $$

	-- Traverse each pair in both directions. UNION removes repeated visits.
	WITH RECURSIVE edges(a,b) AS (
		SELECT supp1, supp2 FROM related
		UNION
		SELECT supp2, supp1 FROM related
	), t(suppkey) AS(

		SELECT b FROM edges WHERE a = start_supp

		UNION

		SELECT e.b FROM t JOIN edges e ON (t.suppkey = e.a)
	)
	SELECT suppkey FROM t
	WHERE suppkey != start_supp
$$ LANGUAGE sql;

ROLLBACK;
