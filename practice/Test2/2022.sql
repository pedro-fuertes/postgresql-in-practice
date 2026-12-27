-- Practice | Test 2 | 2022

-- Task 1
-- For European customers whose 1997 orders total over 500000, show name and total order
-- value. Sort by name descending.

SELECT c_name, sum(o_totalprice)
FROM customer JOIN orders ON (c_custkey = o_custkey)
JOIN nation ON (c_nationkey = n_nationkey)
JOIN region ON (n_regionkey = r_regionkey)
WHERE r_name = 'EUROPE' AND EXTRACT(YEAR FROM o_orderdate) = 1997
GROUP BY c_custkey, c_name
HAVING SUM(o_totalprice) > 500000
ORDER BY 1 DESC;

-- Task 2
-- Show every nation with its highest-spending customers in 1997 and their totals. Include
-- ties and keep nations without qualifying customers, using NULLs.

WITH total_cost AS(
SELECT DISTINCT c_name, c_nationkey, sum(o_totalprice) as total
FROM customer JOIN orders ON (c_custkey = o_custkey)
WHERE EXTRACT(YEAR FROM o_orderdate) = 1997
GROUP BY c_custkey, c_name)

SELECT n_name, c_name, totall FROM(
SELECT DISTINCT n_name, c_name, total_cost.total AS totall, MAX(total_cost.total) OVER (PARTITION BY n_name) AS maximum
FROM nation LEFT JOIN total_cost ON (n_nationkey = total_cost.c_nationkey)
) t
WHERE maximum = totall OR maximum IS NULL;

-- Task 3
-- For every JUMBO PKG part, show its name and total available quantity from Middle
-- Eastern suppliers. Use zero if none are available.

WITH jumbo_pieces AS(
SELECT DISTINCT p_name, p_partkey FROM part
WHERE p_container = 'JUMBO PKG'),

mid_east AS(
SELECT DISTINCT ps_partkey, sum(ps_availqty) AS sumqty FROM
partsupp JOIN supplier ON (ps_suppkey = s_suppkey)
JOIN nation ON (s_nationkey = n_nationkey)
JOIN region ON (n_regionkey = r_regionkey)
WHERE r_name = 'MIDDLE EAST'
GROUP BY ps_partkey)

SELECT jumbo_pieces.p_name, COALESCE(mid_east.sumqty,0) FROM jumbo_pieces LEFT JOIN mid_east ON (jumbo_pieces.p_partkey = mid_east.ps_partkey);

-- Task 4
-- Create customer_no_orders with the customer structure and copy all customers who have
-- never placed an order.

CREATE TABLE customer_no_orders(LIKE customer);

INSERT INTO customer_no_orders SELECT customer.* FROM customer LEFT JOIN orders ON c_custkey = o_custkey WHERE o_custkey IS NULL;
