-- Query tuning demo: how Oracle finds one customer among 200,000.
-- In Oracle APEX, open SQL Workshop > SQL Commands. Run each statement on its own,
-- and press Explain on the SELECTs to see the plan.

-- 1. Build 200,000 test customers
CREATE TABLE demo_cust AS
SELECT LEVEL AS cust_id,
       'Customer_' || LEVEL AS cust_name,
       MOD(LEVEL, 50) AS region_id
FROM dual
CONNECT BY LEVEL <= 200000;

-- 2. Insert one more and gather statistics
INSERT INTO demo_cust (cust_id, cust_name, region_id)
VALUES (200001, 'Customer_200001', 1);

BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'DEMO_CUST'); END;
/

-- ROUND 1 - No index yet: a full table scan
SELECT * FROM demo_cust WHERE cust_name = 'Customer_123456';

-- ROUND 2 - Add an index, then explain the same query again
CREATE INDEX demo_cust_name_ix ON demo_cust(cust_name);

SELECT * FROM demo_cust WHERE cust_name = 'Customer_123456';

-- ROUND 3 - Wrap the column in a function, and the index no longer helps
-- (Rows jumps to 2,000 = Oracle is guessing)
SELECT * FROM demo_cust WHERE UPPER(cust_name) = 'CUSTOMER_123456';

-- ROUND 4 - Add a function-based index, then explain it again
CREATE INDEX demo_cust_upper_ix ON demo_cust(UPPER(cust_name));

SELECT * FROM demo_cust WHERE UPPER(cust_name) = 'CUSTOMER_123456';

-- Gather statistics again so Oracle knows about UPPER(cust_name)
BEGIN DBMS_STATS.GATHER_TABLE_STATS(USER, 'DEMO_CUST'); END;
/

SELECT * FROM demo_cust WHERE UPPER(cust_name) = 'CUSTOMER_123456';

-- OPTIONAL - What the optimizer knows
SELECT column_name, num_distinct
FROM user_tab_col_statistics
WHERE table_name = 'DEMO_CUST';

-- Clean up
DROP TABLE demo_cust PURGE;
