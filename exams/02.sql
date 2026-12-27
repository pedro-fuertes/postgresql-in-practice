-- SQL 2 | 23 April 2026 | Aggregation and medians

-- Task 1
-- For US customers with at least one order, sum extended price × (1 − discount) × tax
-- across all lines. Round each total to two decimals. Show the top ten by tax descending,
-- breaking ties by customer key ascending.

-- Round the sum once to avoid accumulating rounding errors.
SELECT o_custkey, ROUND(SUM((l_extendedprice*(1-l_discount)*l_tax))::numeric,2) AS tax FROM
customer JOIN orders ON (c_custkey = o_custkey)
JOIN lineitem ON (o_orderkey = l_orderkey)
JOIN nation ON (c_nationkey = n_nationkey)
WHERE n_name = 'UNITED STATES'
GROUP BY o_custkey
ORDER BY 2 DESC, o_custkey ASC
LIMIT 10;

-- Task 2
-- For every nation, count all orders and 1-URGENT orders. Include zeros and sort
-- alphabetically.

-- Group both counts by nation before joining them to avoid multiplying orders.
WITH priority_orders AS(
SELECT c_nationkey, count(DISTINCT orders.*) AS total FROM
customer JOIN orders ON (c_custkey = o_custkey)
WHERE o_orderpriority = '1-URGENT'
GROUP BY c_nationkey
),

number_orders AS(
SELECT DISTINCT c_nationkey, count(DISTINCT orders.*) AS total FROM
customer JOIN orders ON (c_custkey = o_custkey)
GROUP BY c_nationkey
)

SELECT DISTINCT n.n_name, COALESCE(no.total,0), COALESCE(po.total,0)
FROM nation n
LEFT JOIN number_orders no ON (no.c_nationkey = n.n_nationkey)
LEFT JOIN priority_orders po ON (po.c_nationkey = n.n_nationkey)
ORDER BY 1;

-- Task 3
-- For US suppliers (nation 24), find parts worth more than 0.1% of total US inventory.
-- Show each part key, its total supply cost times available quantity and its supplier
-- count. Sort by value descending.

SELECT DISTINCT ps_partkey, SUM(ps_supplycost * ps_availqty) AS value, COUNT(DISTINCT s_suppkey)
FROM supplier JOIN partsupp ON (s_suppkey = ps_suppkey)
WHERE s_nationkey =24
GROUP BY ps_partkey
HAVING SUM(ps_supplycost * ps_availqty) > (
	SELECT SUM(ps_supplycost * ps_availqty)*0.001
	FROM supplier JOIN partsupp ON (s_suppkey = ps_suppkey)
	WHERE s_nationkey = 24)
ORDER BY 2 DESC;

-- Task 4
-- For customers with at least four 5-LOW orders in 1993, report the median price of those
-- orders. Take the lower middle price for even counts. Sort by median descending.

-- percentile_disc picks the lower middle price when the count is even.
SELECT DISTINCT o1.o_custkey, percentile_disc(0.5) WITHIN GROUP (ORDER BY o1.o_totalprice) AS median_totalprice FROM orders o1 JOIN orders o2 ON (o1.o_custkey = o2.o_custkey)
WHERE o1.o_orderpriority = '5-LOW' AND o2.o_orderpriority = '5-LOW' AND o1.o_orderkey != o2.o_orderkey AND EXTRACT(YEAR FROM o1.o_orderdate) = 1993 AND EXTRACT(YEAR FROM o2.o_orderdate) = 1993
GROUP BY o1.o_custkey
HAVING count(DISTINCT o1.o_orderkey)>=4
ORDER BY 2 DESC;
