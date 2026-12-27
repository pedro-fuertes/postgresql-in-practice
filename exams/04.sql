-- SQL 4 | 21 May 2026 | Order status and customer value

-- Task 1
-- List order keys in descending order, without duplicates. Include only orders with at
-- least one line and all lines open (O).

SELECT o_orderkey FROM orders JOIN lineitem ON (o_orderkey = l_orderkey)
EXCEPT
SELECT o_orderkey FROM orders JOIN lineitem ON (o_orderkey = l_orderkey)
WHERE l_linestatus != 'O'
ORDER BY 1 DESC;

-- Task 2
-- Find finished orders with multiple suppliers and exactly one late supplier. Return the
-- order, that supplier and their largest delay in days (receipt after commitment). Sort
-- by delay descending, then supplier and order ascending.

SELECT o_orderkey, l.l_suppkey, MAX(l.l_receiptdate - l.l_commitdate) AS delay
FROM orders JOIN lineitem l ON (o_orderkey = l.l_orderkey)
WHERE o_orderstatus = 'F' AND
l.l_receiptdate > l.l_commitdate AND

-- Another supplier handled part of the order.
l_orderkey IN (SELECT l1.l_orderkey FROM lineitem l1
	WHERE l1.l_orderkey = l.l_orderkey AND
	l.l_suppkey != l1.l_suppkey) AND

-- No other supplier delivered late.
l_orderkey NOT IN ( SELECT l2.l_orderkey FROM lineitem l2
	WHERE l2.l_orderkey = l.l_orderkey AND
	l.l_suppkey != l2.l_suppkey AND
	l2.l_receiptdate > l2.l_commitdate)
GROUP BY o_orderkey, l.l_suppkey
ORDER BY 3 DESC, 2, 1;

-- Task 3
-- Copy the columns and rows of nation into nation2. Replace names with nation# followed
-- by the two-digit nation key, including a leading zero when needed.

CREATE TABLE nation2 (LIKE nation);

INSERT INTO nation2 SELECT * FROM nation;

UPDATE nation2
SET n_name = concat('nation#0', n_nationkey)
WHERE n_nationkey < 10;

UPDATE nation2
SET n_name = concat('nation#', n_nationkey)
WHERE n_nationkey >= 10;

-- Task 4
-- Define CustomerLifetimeValue(clv_custkey, clv_value) for all customers. Sum extended
-- price × (1 − discount) × quantity for finalized lines regardless of order status.
-- Return zero for customers with no finalized lines.

-- Keep the status filter in the join so every customer survives.
CREATE VIEW CustomerLifetimeValue AS
SELECT c_custkey AS clv_custkey, COALESCE(SUM((l_extendedprice * (1 - l_discount) * l_quantity)), 0) AS clv_value
FROM customer LEFT JOIN orders ON (c_custkey = o_custkey) LEFT JOIN lineitem ON (o_orderkey = l_orderkey AND l_linestatus = 'F')
GROUP BY c_custkey;
