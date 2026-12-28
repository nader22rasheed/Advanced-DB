-- Part 3, requirement 3.7: branch performance within each region, by quarter of 2026
-- Run one step at a time with Ctrl+Enter

-- Step 1: the total of each branch in each quarter
SELECT b.region, b.branch_code, t.quarter,
       SUM(f.transaction_amount + f.payment_amount) AS total_movements
FROM movementFact f
JOIN timeDimension   t ON t.time_key   = f.time_key
JOIN branchDimension b ON b.branch_key = f.account_branch_key
WHERE t.year = 2026
GROUP BY b.region, b.branch_code, t.quarter
ORDER BY b.region, b.branch_code, t.quarter;

-- Step 2: add the rank of the branch inside its region, for the same quarter
WITH branch_totals AS (
  SELECT b.region, b.branch_code, t.quarter,
         SUM(f.transaction_amount + f.payment_amount) AS total_movements
  FROM movementFact f
  JOIN timeDimension   t ON t.time_key   = f.time_key
  JOIN branchDimension b ON b.branch_key = f.account_branch_key
  WHERE t.year = 2026
  GROUP BY b.region, b.branch_code, t.quarter
)
SELECT region, branch_code, quarter, total_movements,
       RANK() OVER (PARTITION BY region, quarter
                    ORDER BY total_movements DESC) AS region_rank
FROM branch_totals
ORDER BY region, quarter, region_rank;

-- Step 3: add the running total from the start of the year
WITH branch_totals AS (
  SELECT b.region, b.branch_code, t.quarter,
         SUM(f.transaction_amount + f.payment_amount) AS total_movements
  FROM movementFact f
  JOIN timeDimension   t ON t.time_key   = f.time_key
  JOIN branchDimension b ON b.branch_key = f.account_branch_key
  WHERE t.year = 2026
  GROUP BY b.region, b.branch_code, t.quarter
)
SELECT region, branch_code, quarter, total_movements,
       RANK() OVER (PARTITION BY region, quarter
                    ORDER BY total_movements DESC) AS region_rank,
       SUM(total_movements) OVER (PARTITION BY branch_code
                                  ORDER BY quarter) AS running_total
FROM branch_totals
ORDER BY region, branch_code, quarter;

-- Step 4: add the comparison with the previous quarter
WITH branch_totals AS (
  SELECT b.region, b.branch_code, t.quarter,
         SUM(f.transaction_amount + f.payment_amount) AS total_movements
  FROM movementFact f
  JOIN timeDimension   t ON t.time_key   = f.time_key
  JOIN branchDimension b ON b.branch_key = f.account_branch_key
  WHERE t.year = 2026
  GROUP BY b.region, b.branch_code, t.quarter
)
SELECT region, branch_code, quarter, total_movements,
       RANK() OVER (PARTITION BY region, quarter
                    ORDER BY total_movements DESC) AS region_rank,
       SUM(total_movements) OVER (PARTITION BY branch_code
                                  ORDER BY quarter) AS running_total,
       LAG(total_movements) OVER (PARTITION BY branch_code
                                  ORDER BY quarter) AS previous_quarter,
       ROUND(100 * (total_movements - LAG(total_movements) OVER (PARTITION BY branch_code ORDER BY quarter))
                 / LAG(total_movements) OVER (PARTITION BY branch_code ORDER BY quarter), 1) AS change_percent
FROM branch_totals
ORDER BY region, branch_code, quarter;
