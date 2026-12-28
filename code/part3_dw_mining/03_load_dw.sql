-- =========================================================================
-- Part 3 - Load the star schema from the bank tables (ETL, first load)
-- Run as HOMEWORKU, once, after 01_dw_schema.sql and 02_seed_bank_test_data.sql
-- Dimensions first, then the fact table, because the fact needs their keys
-- =========================================================================

-- 1. Time: one row per day, for every year that has movements
INSERT INTO timeDimension (time_key, full_date, month, quarter, year)
SELECT TO_NUMBER(TO_CHAR(d, 'YYYYMMDD')), d,
       EXTRACT(MONTH FROM d), TO_NUMBER(TO_CHAR(d, 'Q')), EXTRACT(YEAR FROM d)
FROM (SELECT first_day + LEVEL - 1 AS d
      FROM (SELECT TRUNC(MIN(movement_date), 'YYYY')                     AS first_day,
                   ADD_MONTHS(TRUNC(MAX(movement_date), 'YYYY'), 12) - 1 AS last_day
            FROM (SELECT Transaction_Date AS movement_date FROM Bank_Transaction
                  UNION ALL
                  SELECT Payment_Date FROM Loan_Payment))
      CONNECT BY LEVEL <= last_day - first_day + 1);

-- 2. Branch: key 0 = "Not applicable"; keys 1-4 must match the subpartitions
--    Address has the form "City - Region - Street"
INSERT INTO branchDimension (branch_key, branch_id, branch_code, city, region, valid_from, valid_to)
VALUES (0, NULL, 'N/A', 'Not applicable', 'Not applicable', DATE '1900-01-01', NULL);

INSERT INTO branchDimension (branch_key, branch_id, branch_code, city, region, valid_from, valid_to)
SELECT ROW_NUMBER() OVER (ORDER BY Branch_ID), Branch_ID, Branch_Code,
       REGEXP_SUBSTR(Address, '(.*?) - (.*?) - ', 1, 1, NULL, 1),
       REGEXP_SUBSTR(Address, '(.*?) - (.*?) - ', 1, 1, NULL, 2),
       DATE '1900-01-01', NULL
FROM Branch;

-- 3. Account
INSERT INTO accountDimension (account_key, account_id, account_number, account_type, opening_date, valid_from, valid_to)
SELECT ROW_NUMBER() OVER (ORDER BY Account_ID), Account_ID, Account_Number, Account_Type,
       Opening_Date, Opening_Date, NULL
FROM Account;

-- 4. Customer: the age group is calculated at the end of 2026, the analysed year
INSERT INTO customerDimension (customer_key, customer_id, full_name, date_of_birth, age_group, valid_from, valid_to)
SELECT ROW_NUMBER() OVER (ORDER BY Customer_ID), Customer_ID, full_name, Date_of_Birth,
       CASE WHEN age < 18  THEN 'Under 18'
            WHEN age <= 25 THEN '18-25'
            WHEN age <= 35 THEN '26-35'
            WHEN age <= 50 THEN '36-50'
            WHEN age <= 65 THEN '51-65'
            ELSE '66+'
       END,
       DATE '1900-01-01', NULL
FROM (SELECT Customer_ID, First_Name || ' ' || Last_Name AS full_name, Date_of_Birth,
             TRUNC(MONTHS_BETWEEN(DATE '2026-12-31', Date_of_Birth) / 12) AS age
      FROM Customer);

-- 5. Movement type
INSERT INTO movementTypeDimension (movement_type_key, type_name, category) VALUES (1, 'DEPOSIT',      'TRANSACTION');
INSERT INTO movementTypeDimension (movement_type_key, type_name, category) VALUES (2, 'WITHDRAWAL',   'TRANSACTION');
INSERT INTO movementTypeDimension (movement_type_key, type_name, category) VALUES (3, 'TRANSFER',     'TRANSACTION');
INSERT INTO movementTypeDimension (movement_type_key, type_name, category) VALUES (4, 'LOAN_PAYMENT', 'LOAN_PAYMENT');

-- 6. Loan: key 0 = "Not applicable"
INSERT INTO loanDimension (loan_key, loan_id, loan_amount, interest_rate, term_months, valid_from, valid_to)
VALUES (0, NULL, NULL, NULL, NULL, DATE '1900-01-01', NULL);

INSERT INTO loanDimension (loan_key, loan_id, loan_amount, interest_rate, term_months, valid_from, valid_to)
SELECT ROW_NUMBER() OVER (ORDER BY Loan_ID), Loan_ID, Loan_Amount, Interest_Rate, Term, Application_Date, NULL
FROM Loan;

-- 7. Fact: transactions and loan payments become one list of movements
--    A transfer is counted once, on the sender's account
--    Customer: the card holder or the loan payer; otherwise the owner with the largest share,
--    marked 'Y' (estimated) when the account has more than one owner
--    Pending and failed loan payments are not money movements, so they are not loaded
INSERT INTO movementFact (movement_key, customer_key, movement_type_key, loan_key, time_key, account_key,
                          account_branch_key, processing_branch_key, customer_estimated,
                          transaction_amount, payment_amount, late_fee)
WITH main_owner AS (
    SELECT Account_ID,
           MAX(Customer_ID) KEEP (DENSE_RANK FIRST ORDER BY Ownership_Share DESC, Customer_ID) AS customer_id,
           COUNT(*) AS owners
    FROM Customer_Account
    GROUP BY Account_ID
),
movement AS (
    SELECT TRUNC(t.Transaction_Date) AS movement_date, t.Transaction_Type AS type_name,
           t.Sender_Account_ID AS account_id, k.Customer_ID AS known_customer_id,
           NULL AS loan_id, t.Employee_ID AS employee_id,
           t.Amount AS transaction_amount, 0 AS payment_amount, 0 AS late_fee,
           1 AS source_no, t.Transaction_ID AS source_id
    FROM Bank_Transaction t
    LEFT JOIN Card k ON k.Card_ID = t.Card_ID
    UNION ALL
    SELECT TRUNC(p.Payment_Date), 'LOAN_PAYMENT', p.Account_ID, p.Customer_ID, p.Loan_ID, NULL,
           0, p.Payment_Amount, NVL(p.Late_Fee, 0), 2, p.Payment_ID
    FROM Loan_Payment p
    WHERE p.Payment_Status IN ('COMPLETED', 'LATE')
)
SELECT ROW_NUMBER() OVER (ORDER BY m.movement_date, m.source_no, m.source_id),
       cd.customer_key, ty.movement_type_key, NVL(ld.loan_key, 0), td.time_key, ad.account_key,
       ab.branch_key, NVL(pb.branch_key, 0),
       CASE WHEN m.known_customer_id IS NULL AND o.owners > 1 THEN 'Y' ELSE 'N' END,
       m.transaction_amount, m.payment_amount, m.late_fee
FROM movement m
JOIN Account a               ON a.Account_ID = m.account_id
JOIN main_owner o            ON o.Account_ID = m.account_id
JOIN timeDimension td        ON td.full_date = m.movement_date
JOIN movementTypeDimension ty ON ty.type_name = m.type_name
-- Each join picks the version that was valid on the day of the movement
JOIN customerDimension cd    ON cd.customer_id = NVL(m.known_customer_id, o.customer_id)
                            AND m.movement_date >= cd.valid_from AND m.movement_date <= NVL(cd.valid_to, DATE '9999-12-31')
JOIN accountDimension ad     ON ad.account_id = m.account_id
                            AND m.movement_date >= ad.valid_from AND m.movement_date <= NVL(ad.valid_to, DATE '9999-12-31')
JOIN branchDimension ab      ON ab.branch_id = a.Branch_ID
                            AND m.movement_date >= ab.valid_from AND m.movement_date <= NVL(ab.valid_to, DATE '9999-12-31')
LEFT JOIN Employee e         ON e.Employee_ID = m.employee_id
LEFT JOIN branchDimension pb ON pb.branch_id = e.Branch_ID
                            AND m.movement_date >= pb.valid_from AND m.movement_date <= NVL(pb.valid_to, DATE '9999-12-31')
LEFT JOIN loanDimension ld   ON ld.loan_id = m.loan_id
                            AND m.movement_date >= ld.valid_from AND m.movement_date <= NVL(ld.valid_to, DATE '9999-12-31');

COMMIT;

-- Check 1: both rows must be identical
SELECT 'BANK' AS source, t.n + p.n AS movements, t.amount AS transactions, p.amount AS payments, p.fees AS late_fees
FROM (SELECT COUNT(*) AS n, SUM(Amount) AS amount FROM Bank_Transaction) t
CROSS JOIN (SELECT COUNT(*) AS n, SUM(Payment_Amount) AS amount, SUM(Late_Fee) AS fees
            FROM Loan_Payment WHERE Payment_Status IN ('COMPLETED', 'LATE')) p
UNION ALL
SELECT 'STAR', COUNT(*), SUM(transaction_amount), SUM(payment_amount), SUM(late_fee) FROM movementFact;

-- Check 2: movements whose type does not match the amount column (must be 0)
SELECT COUNT(*) AS type_mismatches
FROM movementFact f
JOIN movementTypeDimension t ON t.movement_type_key = f.movement_type_key
WHERE (t.category = 'TRANSACTION'  AND f.transaction_amount = 0)
   OR (t.category = 'LOAN_PAYMENT' AND f.payment_amount = 0);
