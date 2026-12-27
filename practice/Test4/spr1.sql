-- Practice | Test 4 review | Revisiting Test 1 (2022)

-- Task 1
-- List August orders with priority 1-URGENT or 2-HIGH and at least one line shipped over
-- 120 days after ordering. Show key, date and priority. Put urgent orders first, then
-- newest dates and smallest keys.

SELECT DISTINCT o_orderkey, o_orderdate, o_orderpriority
FROM orders JOIN lineitem ON (o_orderkey = l_orderkey)
WHERE l_shipdate - o_orderdate > 120
AND EXTRACT(MONTH FROM o_orderdate) = 08
AND (o_orderpriority = '2-HIGH' OR o_orderpriority = '1-URGENT')
ORDER BY 3, 2 DESC, 1;

-- Task 2
-- List order keys ascending for orders with multiple lines that all share one shipping
-- mode.

SELECT l_orderkey FROM lineitem
WHERE l_linenumber > 1
EXCEPT
SELECT l1.l_orderkey FROM lineitem l1 JOIN lineitem l2 ON (l1.l_orderkey = l2.l_orderkey)
WHERE l1.l_linenumber != l2.l_linenumber AND l1.l_shipmode != l2.l_shipmode
ORDER BY 1;

-- Task 3
-- Add a cascading foreign key from nation to region. Insert a region and an Australian
-- nation row, delete the new region, then verify that the nation row disappeared.

BEGIN;

ALTER TABLE nation ADD FOREIGN KEY (n_regionkey) REFERENCES region(r_regionkey) ON DELETE CASCADE;

INSERT INTO region VALUES (5,'OCEANIA', 'task3');
INSERT INTO nation VALUES (25, 'AUSTRALIA', 5, 'task3');

SELECT * FROM region WHERE r_regionkey = 5;
SELECT * FROM nation WHERE n_regionkey = 5;

DELETE FROM region WHERE r_regionkey = 5;

SELECT * FROM nation WHERE n_regionkey = 5;

ROLLBACK;

-- Task 4
-- List customer keys with no orders, in ascending order.

SELECT c_custkey FROM customer LEFT JOIN orders ON (c_custkey = o_custkey)
WHERE o_orderkey IS NULL
ORDER BY 1;

-- Task 5
-- Increase the account balance of every European customer by 10%.

BEGIN;
UPDATE customer
SET c_acctbal = c_acctbal*1.1 WHERE c_custkey IN(
	SELECT c_custkey FROM customer JOIN nation ON (c_nationkey = n_nationkey) JOIN
	region ON (n_regionkey = r_regionkey)
	WHERE r_name = 'EUROPE'
);
ROLLBACK;
