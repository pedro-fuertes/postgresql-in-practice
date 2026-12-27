-- Practice | Test 1 | 2022

-- Task 1
-- List August orders with priority 1-URGENT or 2-HIGH and at least one line shipped over
-- 120 days after ordering. Show key, date and priority. Put urgent orders first, then
-- newest dates and smallest keys.

SELECT o_orderkey, o_orderdate, o_orderpriority FROM (
	SELECT DISTINCT o_orderkey, o_orderdate, o_orderpriority FROM orders JOIN lineitem ON (o_orderkey = l_orderkey)
	WHERE l_shipdate - o_orderdate > 120 AND EXTRACT(MONTH FROM o_orderdate) = '08' AND (o_orderpriority = '2-HIGH' OR o_orderpriority = '1-URGENT')
) t
ORDER BY o_orderpriority = '1-URGENT' DESC, 2 DESC, 1;

-- Task 2
-- List order keys ascending for orders with multiple lines that all share one shipping
-- mode.

SELECT l_orderkey FROM lineitem
GROUP BY l_orderkey
HAVING count(*) > 1
EXCEPT
SELECT l1.l_orderkey FROM lineitem l1 JOIN lineitem l2 ON (l1.l_orderkey = l2.l_orderkey)
WHERE l1.l_shipmode != l2.l_shipmode
ORDER BY 1;

-- Task 3
-- Add a cascading foreign key from nation to region. Insert a region and an Australian
-- nation row, delete the new region, then verify that the nation row disappeared.

ALTER TABLE nation ADD FOREIGN KEY (n_regionkey) REFERENCES region(r_regionkey) ON DELETE CASCADE;

INSERT INTO region VALUES(5, 'OCEANIA', 'COMMENT');
INSERT INTO nation VALUES (25, 'AUSTRALIA', 5,'COMMENT');

DELETE FROM region WHERE r_name = 'OCEANIA';

SELECT * FROM nation
WHERE n_name = 'AUSTRALIA';

-- Task 4
-- List customer keys with no orders, in ascending order.

SELECT c_custkey FROM customer
EXCEPT
SELECT c_custkey FROM customer JOIN orders ON (c_custkey = o_custkey)
ORDER BY c_custkey;

-- Task 5
-- Increase the account balance of every European customer by 10%.

UPDATE customer SET c_acctbal = c_acctbal * 1.1 WHERE c_nationkey IN (SELECT n_nationkey FROM nation JOIN region ON (n_regionkey = r_regionkey)
WHERE r_name = 'EUROPE');
