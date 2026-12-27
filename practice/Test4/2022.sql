-- Practice | Test 4 | 2022

-- Task 1
-- Show each nation with its highest and lowest customer account balances. Sort by nation
-- name.

SELECT n_name, MAX(c_acctbal) AS richest, MIN(c_acctbal) AS poorer
FROM nation LEFT JOIN customer ON (n_nationkey = c_nationkey)
GROUP BY n_name
ORDER BY 1;

-- Second attempt
SELECT n_name, MAX(c_acctbal), MIN(c_acctbal)
FROM nation LEFT JOIN customer ON (n_nationkey = c_nationkey)
GROUP BY n_nationkey
ORDER BY 1;

-- Task 2
-- Add an order foreign key on lineitem with cascading updates and restricted deletes. Use
-- a trigger to delete the lines first only when the order is open.

BEGIN;

ALTER TABLE lineitem DROP CONSTRAINT IF EXISTS lineitem_l_orderkey_fkey;
ALTER TABLE lineitem DROP CONSTRAINT IF EXISTS lineitem_l_orderkey_fkey1;

ALTER TABLE lineitem ADD FOREIGN KEY (l_orderkey) REFERENCES orders(o_orderkey) ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE OR REPLACE FUNCTION delete_l() RETURNS TRIGGER AS $$
BEGIN
	IF (old.o_orderstatus = 'O') THEN
		DELETE FROM lineitem WHERE OLD.o_orderkey = l_orderkey;
	END IF;
	RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER del_lineitem BEFORE DELETE ON orders
FOR EACH ROW EXECUTE FUNCTION delete_l();

ROLLBACK;

-- Second attempt
ALTER TABLE lineitem ADD FOREIGN KEY (l_orderkey) REFERENCES orders(o_orderkey) ON DELETE RESTRICT ON UPDATE CASCADE;

CREATE FUNCTION delete_if() RETURNS TRIGGER AS $$
BEGIN
IF OLD.o_orderstatus = 'O' THEN
	DELETE FROM lineitem WHERE
		l_orderkey = OLD.o_orderkey;
END IF;
RETURN OLD;
END;
$$LANGUAGE plpgsql;

CREATE TRIGGER delete_order BEFORE DELETE ON orders FOR EACH ROW EXECUTE FUNCTION delete_if();

-- Task 3
-- For orders up to key 100, list order and line numbers for every line tied for the
-- highest non-null quantity in its order. Sort by order and line ascending.

SELECT l_orderkey, l_linenumber FROM lineitem
WHERE (l_orderkey,l_quantity) IN
	(SELECT l_orderkey, MAX(l_quantity) FROM lineitem
	GROUP BY l_orderkey) AND l_orderkey <= 100 AND l_quantity IS NOT NULL
ORDER BY 1, 2;

-- Second attempt
SELECT l_orderkey, l_linenumber FROM lineitem
WHERE l_orderkey <= 100 AND l_quantity IS NOT NULL
GROUP BY l_orderkey, l_linenumber
HAVING (l_orderkey,l_quantity) IN (SELECT l1.l_orderkey, MAX(l1.l_quantity)
	FROM lineitem l1
	GROUP BY l1.l_orderkey)
ORDER BY 1, 2;

-- Alternative with a correlated subquery
SELECT l_orderkey, l_linenumber FROM lineitem l2
WHERE l_orderkey <= 100 AND l_quantity IS NOT NULL
AND l_quantity = (SELECT MAX(l_quantity)
	FROM lineitem l1
	WHERE l1.l_orderkey = l2.l_orderkey)
ORDER BY 1, 2;

-- Task 4
-- For every customer region and supplier region pair, show both names and the total
-- extended price after discount and tax, including pairs with no sales. Sort by amount,
-- customer region and supplier region.

SELECT r1.r_name, r2.r_name,
COALESCE(SUM(l_extendedprice*(1+l_tax)*(1-l_discount)),0) AS amount_paid
FROM region AS r1 CROSS JOIN region AS r2
LEFT JOIN nation AS n1 ON (n1.n_regionkey = r1.r_regionkey)
LEFT JOIN nation AS n2 ON (n2.n_regionkey = r2.r_regionkey)
LEFT JOIN (lineitem JOIN Orders ON (o_orderkey = l_orderkey)
	JOIN customer ON (c_custkey = o_custkey)
	JOIN supplier ON (l_suppkey = s_suppkey)
) AS foo ON n1.n_nationkey = c_nationkey AND n2.n_nationkey = s_nationkey
GROUP BY r1.r_regionkey, r2.r_regionkey
ORDER BY 3, 1, 2;

-- Second attempt
SELECT r1.r_name, r2.r_name, COALESCE(SUM((l_extendedprice*(1+l_tax)*(1-l_discount))),0) AS total_amount FROM
region r1 CROSS JOIN region r2
LEFT JOIN nation n1 ON (r1.r_regionkey = n1.n_regionkey)
LEFT JOIN nation n2 ON (r2.r_regionkey = n2.n_regionkey)
LEFT JOIN (lineitem JOIN orders ON (l_orderkey = o_orderkey)
	JOIN customer ON (c_custkey = o_custkey)
	JOIN supplier ON (l_suppkey = s_suppkey)
	) AS foo ON (n1.n_nationkey = c_nationkey AND n2.n_nationkey = s_nationkey)
GROUP BY r1.r_regionkey, r2.r_regionkey
ORDER BY 3, 1 ,2;
