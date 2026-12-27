-- Practice | Test 4 review | Revisiting Test 2 (2022)

-- Task 1
-- For European customers whose 1997 orders total over 500000, show name and total order
-- value. Sort by name descending.

SELECT DISTINCT c_name, SUM(o_totalprice) FROM customer JOIN orders ON (c_custkey = o_custkey)
JOIN nation ON (c_nationkey = n_nationkey) JOIN region ON (n_regionkey = r_regionkey)
WHERE EXTRACT(YEAR FROM o_orderdate) = 1997 AND r_name = 'EUROPE'
GROUP BY c_custkey
HAVING SUM(o_totalprice) > 500000
ORDER BY 1 DESC;

-- Task 2
-- Show every nation with its highest-spending customers in 1997 and their totals. Include
-- ties and keep nations without qualifying customers, using NULLs.

WITH scc AS
(SELECT c_nationkey, c_name, SUM(o_totalprice) AS total
FROM customer JOIN orders ON (o_custkey = c_custkey)
WHERE EXTRACT(YEAR FROM o_orderdate) = 1997
GROUP BY c_custkey)

SELECT n_name, c_name, total FROM nation
LEFT JOIN (
	SELECT c_nationkey, MAX(total) AS total
	FROM scc
	GROUP BY c_nationkey
) AS foo ON (c_nationkey = n_nationkey)
NATURAL LEFT JOIN scc;

-- Task 3
-- For every JUMBO PKG part, show its name and total available quantity from Middle
-- Eastern suppliers. Use zero if none are available.

SELECT p_name, COALESCE(SUM(ps_availqty),0) FROM
(SELECT ps_partkey, ps_availqty FROM
partsupp JOIN supplier ON (ps_suppkey = s_suppkey)
JOIN nation ON (s_nationkey = n_nationkey)
JOIN region ON (n_regionkey = r_regionkey)
WHERE r_name = 'MIDDLE EAST') AS foo
RIGHT JOIN part ON (p_partkey = ps_partkey)
WHERE p_container = 'JUMBO PKG'
GROUP BY p_partkey;

-- Alternative using a left join
SELECT
    p.p_name,
    COALESCE(SUM(ps.ps_availqty), 0) AS total_availability
FROM part p
LEFT JOIN (
    partsupp ps
    JOIN supplier s ON ps.ps_suppkey = s.s_suppkey
    JOIN nation n ON s.s_nationkey = n.n_nationkey
    JOIN region r ON n.n_regionkey = r.r_regionkey
                 AND r.r_name = 'MIDDLE EAST'
) ON p.p_partkey = ps.ps_partkey
WHERE p.p_container = 'JUMBO PKG'
GROUP BY p.p_partkey, p.p_name
ORDER BY p.p_name;

-- Task 4
-- Create customer_no_orders with the customer structure and copy all customers who have
-- never placed an order.

BEGIN;
CREATE TABLE customer_no_orders (LIKE customer);

INSERT INTO customer_no_orders SELECT customer.* FROM customer LEFT JOIN orders ON (c_custkey = o_custkey) WHERE o_orderkey IS NULL;

ROLLBACK;
