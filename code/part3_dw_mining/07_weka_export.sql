-- Part 3, requirement 3.8: customer data for the Weka prediction
-- Loan_Default = Yes when the customer paid late 2 times or more
-- Income level comes from the average monthly income deposit:
--   LOW under 1500, MEDIUM 1500 up to 3000, HIGH 3000 or more
-- Only customers with loan payments and income deposits are included

-- Step 1: one row per customer (run with Ctrl+Enter)
WITH loan_history AS (       -- how many payments of each customer were late
  SELECT customer_id, account_id,
         SUM(CASE WHEN payment_status = 'LATE' THEN 1 ELSE 0 END) AS late_payments
  FROM Loan_Payment
  WHERE payment_status IN ('COMPLETED', 'LATE')
  GROUP BY customer_id, account_id
),
income AS (                  -- average monthly income deposit of each account
  SELECT sender_account_id AS account_id, AVG(amount) AS avg_income
  FROM Bank_Transaction
  WHERE transaction_type = 'DEPOSIT' AND description = 'Monthly income'
  GROUP BY sender_account_id
),
customer_data AS (
  SELECT h.customer_id, a.account_type, i.avg_income, h.late_payments,
         TRUNC(MONTHS_BETWEEN(DATE '2026-12-31', c.date_of_birth) / 12) AS age,
         (SELECT COUNT(*) FROM Card k
          WHERE k.customer_id = h.customer_id AND k.card_type = 'CREDIT') AS credit_cards
  FROM loan_history h
  JOIN Customer c ON c.customer_id = h.customer_id
  JOIN Account  a ON a.account_id  = h.account_id
  JOIN income   i ON i.account_id  = h.account_id
)
SELECT customer_id,
       CASE WHEN age <= 25 THEN '18-25' WHEN age <= 35 THEN '26-35'
            WHEN age <= 50 THEN '36-50' WHEN age <= 65 THEN '51-65'
            ELSE '66+' END                                        AS age_group,
       account_type,
       CASE WHEN credit_cards > 0 THEN 'YES' ELSE 'NO' END        AS has_credit_card,
       CASE WHEN avg_income < 1500 THEN 'LOW'
            WHEN avg_income < 3000 THEN 'MEDIUM' ELSE 'HIGH' END  AS income_level,
       CASE WHEN late_payments >= 2 THEN 'Yes' ELSE 'No' END      AS loan_default
FROM customer_data
ORDER BY customer_id;

-- Step 2: the same rows as an ARFF file (select from here to the end, run with F5)
SET PAGESIZE 0
SET FEEDBACK OFF
SET HEADING OFF
PROMPT @relation loan_default
PROMPT
PROMPT @attribute age_group {18-25,26-35,36-50,51-65,66+}
PROMPT @attribute account_type {SAVINGS,CHECKING,BUSINESS}
PROMPT @attribute has_credit_card {YES,NO}
PROMPT @attribute income_level {LOW,MEDIUM,HIGH}
PROMPT @attribute loan_default {No,Yes}
PROMPT
PROMPT @data
WITH loan_history AS (       -- how many payments of each customer were late
  SELECT customer_id, account_id,
         SUM(CASE WHEN payment_status = 'LATE' THEN 1 ELSE 0 END) AS late_payments
  FROM Loan_Payment
  WHERE payment_status IN ('COMPLETED', 'LATE')
  GROUP BY customer_id, account_id
),
income AS (                  -- average monthly income deposit of each account
  SELECT sender_account_id AS account_id, AVG(amount) AS avg_income
  FROM Bank_Transaction
  WHERE transaction_type = 'DEPOSIT' AND description = 'Monthly income'
  GROUP BY sender_account_id
),
customer_data AS (
  SELECT h.customer_id, a.account_type, i.avg_income, h.late_payments,
         TRUNC(MONTHS_BETWEEN(DATE '2026-12-31', c.date_of_birth) / 12) AS age,
         (SELECT COUNT(*) FROM Card k
          WHERE k.customer_id = h.customer_id AND k.card_type = 'CREDIT') AS credit_cards
  FROM loan_history h
  JOIN Customer c ON c.customer_id = h.customer_id
  JOIN Account  a ON a.account_id  = h.account_id
  JOIN income   i ON i.account_id  = h.account_id
)
SELECT age_group || ',' || account_type || ',' || has_credit_card || ',' ||
       income_level || ',' || loan_default AS arff_row
FROM (
  SELECT customer_id,
       CASE WHEN age <= 25 THEN '18-25' WHEN age <= 35 THEN '26-35'
            WHEN age <= 50 THEN '36-50' WHEN age <= 65 THEN '51-65'
            ELSE '66+' END                                        AS age_group,
       account_type,
       CASE WHEN credit_cards > 0 THEN 'YES' ELSE 'NO' END        AS has_credit_card,
       CASE WHEN avg_income < 1500 THEN 'LOW'
            WHEN avg_income < 3000 THEN 'MEDIUM' ELSE 'HIGH' END  AS income_level,
       CASE WHEN late_payments >= 2 THEN 'Yes' ELSE 'No' END      AS loan_default
  FROM customer_data
)
ORDER BY customer_id;
