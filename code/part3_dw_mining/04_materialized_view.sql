-- =========================================================================
-- Part 3 - Task 3.5: Materialized view with fast refresh
-- Run as HOMEWORKU, step by step, after 03_load_dw.sql
-- =========================================================================

-- Step 1. The query whose result we want to save
SELECT t.year, t.quarter, b.region,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements,
       SUM(f.late_fee)                              AS total_late_fees
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
GROUP BY t.year, t.quarter, b.region
ORDER BY t.year, t.quarter, b.region;

-- Step 2. Save the result as a materialized view (first version, without logs)
CREATE MATERIALIZED VIEW movementSummaryMV
BUILD IMMEDIATE
REFRESH COMPLETE ON DEMAND
AS
SELECT t.year, t.quarter, b.region,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements,
       SUM(f.late_fee)                              AS total_late_fees
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
GROUP BY t.year, t.quarter, b.region;

SELECT * FROM movementSummaryMV ORDER BY year, quarter, region;

-- Step 3. Add one test movement: a deposit of 1000 in DM-001 (Central), fourth quarter
--         It exists only in the star schema and is deleted in step 5
INSERT INTO movementFact (movement_key, customer_key, movement_type_key, loan_key, time_key, account_key,
                          account_branch_key, processing_branch_key, transaction_amount)
VALUES (900001, 1, 1, 0, 20261228, 1, 1, 1, 1000);

COMMIT;

-- Compare the real total with the saved total for Central, fourth quarter
SELECT 'REAL' AS source, SUM(f.transaction_amount + f.payment_amount) AS total_movements
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
WHERE t.year = 2026 AND t.quarter = 4 AND b.region = 'Central'
UNION ALL
SELECT 'SAVED', total_movements
FROM movementSummaryMV
WHERE year = 2026 AND quarter = 4 AND region = 'Central';

-- Step 4. Logs that record every change in the three source tables
CREATE MATERIALIZED VIEW LOG ON movementFact
WITH SEQUENCE, ROWID (time_key, account_branch_key, transaction_amount, payment_amount, late_fee)
INCLUDING NEW VALUES;

CREATE MATERIALIZED VIEW LOG ON timeDimension
WITH SEQUENCE, ROWID (time_key, year, quarter)
INCLUDING NEW VALUES;

CREATE MATERIALIZED VIEW LOG ON branchDimension
WITH SEQUENCE, ROWID (branch_key, region)
INCLUDING NEW VALUES;

-- Create the materialized view again, now with fast refresh
-- Fast refresh of a SUM needs the COUNT columns
DROP MATERIALIZED VIEW movementSummaryMV;

CREATE MATERIALIZED VIEW movementSummaryMV
BUILD IMMEDIATE
REFRESH FAST ON DEMAND
AS
SELECT t.year, t.quarter, b.region,
       SUM(f.transaction_amount + f.payment_amount)   AS total_movements,
       SUM(f.late_fee)                                AS total_late_fees,
       COUNT(f.transaction_amount + f.payment_amount) AS count_amounts,
       COUNT(f.late_fee)                              AS count_late_fees,
       COUNT(*)                                       AS movement_count
FROM movementFact f, timeDimension t, branchDimension b
WHERE t.time_key   = f.time_key
  AND b.branch_key = f.account_branch_key
GROUP BY t.year, t.quarter, b.region;

-- Check: the refresh method must be FAST
SELECT mview_name, refresh_method, refresh_mode, staleness
FROM user_mviews;

-- Step 5. Delete the test movement, then refresh from the log only
DELETE FROM movementFact WHERE movement_key = 900001;

COMMIT;

-- What the log recorded: one deleted row (D)
SELECT dmltype$$ AS change_type, time_key, account_branch_key, transaction_amount
FROM mlog$_movementFact;

-- Saved total before the refresh: still includes the deleted 1000
SELECT total_movements AS before_refresh
FROM movementSummaryMV
WHERE year = 2026 AND quarter = 4 AND region = 'Central';

-- 'F' = fast refresh
EXECUTE DBMS_MVIEW.REFRESH('movementSummaryMV', 'F');

-- Saved total after the refresh
SELECT total_movements AS after_refresh
FROM movementSummaryMV
WHERE year = 2026 AND quarter = 4 AND region = 'Central';

-- Proof that the last refresh was fast, and that the log is empty again
SELECT CAST(mview_name AS VARCHAR2(20)) AS view_name, last_refresh_type, staleness,
       (SELECT COUNT(*) FROM mlog$_movementFact) AS rows_in_log
FROM user_mviews;
