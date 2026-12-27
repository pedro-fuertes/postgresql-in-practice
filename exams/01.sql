-- SQL 1 | 16 April 2026 | Orders and returns

-- Task 1
-- List distinct part numbers shipped by French suppliers after 1 October 1998 for orders
-- placed on or after 1 January 1993. Sort by part number ascending.

SELECT DISTINCT l.l_partkey FROM lineitem l JOIN orders o ON (l.l_orderkey) = o.o_orderkey JOIN partsupp p ON (p.ps_suppkey = l.l_suppkey) JOIN supplier s ON (s.s_suppkey = p.ps_suppkey) JOIN nation n ON (n.n_nationkey = s.s_nationkey)
WHERE o.o_orderdate >= make_date(1993,01,01) AND n.n_name = 'FRANCE' AND
l.l_shipdate > make_date(1998,10,01)
ORDER BY 1;

-- Task 2
-- Find parts supplied from both the US and Canada. Show each part number and name once,
-- ordered by part number.

SELECT DISTINCT p_partkey, p_name FROM part JOIN partsupp ps1 ON (p_partkey = ps1.ps_partkey) JOIN partsupp ps2 ON (p_partkey = ps2.ps_partkey) JOIN supplier s1 ON (s1.s_suppkey = ps1.ps_suppkey) JOIN supplier s2 ON (s2.s_suppkey = ps2.ps_suppkey)
JOIN nation n1 ON (s1.s_nationkey = n1.n_nationkey) JOIN nation n2 ON (s2.s_nationkey = n2.n_nationkey)
WHERE ps1.ps_partkey = ps2.ps_partkey AND n1.n_name = 'UNITED STATES' AND n2.n_name = 'CANADA'
ORDER BY 1;

-- Task 3
-- Insert a part with a key above 20000. Show all columns of parts without suppliers, then
-- delete all parts with keys above 20000.

INSERT INTO part VALUES (20001, 'task', 'Manufacturer#10', 'Brand#14', 'TASK', 7, 'LG',901.0,'Comment');

SELECT part.* FROM part LEFT JOIN partsupp ON (p_partkey = ps_partkey)
WHERE ps_suppkey IS NULL;

DELETE FROM part WHERE p_partkey > 20000;

-- Task 4
-- Store at most one return per order line, allowing partial returns. Keep only the line
-- identifiers and a positive quantity. Define the primary and foreign keys.

-- The order key alone cannot identify which item was returned.
CREATE TABLE returns(
 r_orderkey bigint,
 r_linenumber bigint,
 r_quantityreturned double precision NOT NULL CHECK (r_quantityreturned > 0),
 PRIMARY KEY (r_orderkey, r_linenumber),
 FOREIGN KEY (r_orderkey, r_linenumber) REFERENCES lineitem(l_orderkey, l_linenumber)
);

-- Task 5
-- Show complete return records where the returned quantity exceeds the quantity ordered
-- on that same line.

-- Sample return for line 1 of order 1.
INSERT INTO returns VALUES (1,1,20);

SELECT r.*
FROM returns r JOIN lineitem l ON (r.r_orderkey = l.l_orderkey) AND (r.r_linenumber = l.l_linenumber)
WHERE r.r_quantityreturned > l.l_quantity;
