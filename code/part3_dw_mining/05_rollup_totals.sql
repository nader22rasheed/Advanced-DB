-- Part 3, requirement 3.6: movements and late fees of 2026
-- by region, city and quarter, with region subtotals and the bank total
-- Run one step at a time with Ctrl+Enter

-- Step 1: the detail rows only (region, city, quarter)
SELECT b.region, b.city, t.quarter,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements,
       SUM(f.late_fee)                              AS total_late_fees
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
WHERE t.year = 2026
GROUP BY b.region, b.city, t.quarter
ORDER BY b.region, b.city, t.quarter;

-- Step 2: add the region subtotals and the bank total
-- (city, quarter) is one unit, so ROLLUP removes both together
-- and gives no subtotal per city
SELECT b.region, b.city, t.quarter,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements,
       SUM(f.late_fee)                              AS total_late_fees
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
WHERE t.year = 2026
GROUP BY ROLLUP(b.region, (b.city, t.quarter))
ORDER BY b.region, b.city, t.quarter;

-- Step 3: replace the empty cells of the total rows with clear labels
-- GROUPING(column) returns 1 when the row is a total over that column
SELECT CASE WHEN GROUPING(b.region) = 1 THEN 'BANK TOTAL' ELSE b.region END AS region,
       CASE WHEN GROUPING(b.region) = 1 THEN 'All cities'
            WHEN GROUPING(b.city)   = 1 THEN 'REGION TOTAL'
            ELSE b.city END                                                AS city,
       CASE WHEN GROUPING(t.quarter) = 1 THEN 'All'
            ELSE TO_CHAR(t.quarter) END                                    AS quarter,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements,
       SUM(f.late_fee)                              AS total_late_fees
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
WHERE t.year = 2026
GROUP BY ROLLUP(b.region, (b.city, t.quarter))
ORDER BY GROUPING(b.region), b.region, GROUPING(b.city), b.city, t.quarter;
