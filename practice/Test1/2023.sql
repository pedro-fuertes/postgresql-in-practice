-- Practice | Test 1 | 2023

-- Task 1
-- Find the keys and names of customers whose phone numbers start with 34-83.

SELECT c_custkey, c_name FROM customer
WHERE c_phone LIKE '34-83%';

-- Task 2
-- Show US customers in the BUILDING segment with balances above 9000. Return complete
-- rows ordered by customer name.

SELECT customer.* FROM customer JOIN nation ON (customer.c_nationkey = nation.n_nationkey)
WHERE n_name = 'UNITED STATES' AND c_mktsegment = 'BUILDING' AND c_acctbal > 9000
ORDER BY c_name;

-- Task 3
-- List Asian suppliers of size 50 parts whose type ends in BRUSHED BRASS.

SELECT DISTINCT s_name FROM supplier JOIN partsupp ON (s_suppkey = ps_suppkey) JOIN part ON (p_partkey = ps_partkey) JOIN nation ON (n_nationkey= s_nationkey) JOIN region ON (r_regionkey = n_regionkey)
WHERE r_name = 'ASIA' AND p_type LIKE '%BRUSHED BRASS' AND p_size = 50;

-- Task 4
-- Insert a line for a missing order and explain why adding an ON UPDATE CASCADE foreign
-- key fails. Fix the line, add the key, change the order number and verify that the lines
-- follow.

INSERT INTO lineitem (
    l_orderkey,
    l_partkey,
    l_suppkey,
    l_linenumber,
    l_quantity,
    l_extendedprice,
    l_discount,
    l_tax,
    l_returnflag,
    l_linestatus,
    l_shipdate,
    l_commitdate,
    l_receiptdate,
    l_shipinstruct,
    l_shipmode,
    l_comment
)
VALUES (
    999999999,
    1,
    1,
    7,
    10,
    100.0,
    0.0,
    0.0,
    'N',
    'O',
    CURRENT_DATE,
    CURRENT_DATE,
    CURRENT_DATE,
    'DELIVER IN PERSON',
    'AIR',
    'test'
);

-- This fails while order 999999999 is missing. Run separately to see the error.
-- ALTER TABLE lineitem ADD FOREIGN KEY (l_orderkey) REFERENCES orders(o_orderkey) ON UPDATE CASCADE;

UPDATE lineitem
SET l_orderkey = 32
WHERE l_orderkey = 999999999;

-- Line 7 is free on order 32. The foreign key can now be added.
ALTER TABLE lineitem ADD FOREIGN KEY (l_orderkey) REFERENCES orders(o_orderkey) ON UPDATE CASCADE;

UPDATE orders
SET o_orderkey= 70000
WHERE o_orderkey = 32;

SELECT * FROM lineitem
WHERE l_orderkey = 70000;
