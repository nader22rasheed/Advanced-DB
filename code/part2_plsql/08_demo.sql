-- =========================================================================
-- Part 2 - Demo: One readable example per task (2.1 to 2.6)
-- Run as HOMEWORKU (orcl_homeworku) with "Run Script" (F5): the whole file,
-- or the setup first and then one section at a time
-- New rows use IDs from 990001 and are rolled back at the start and the end.
-- A comment starting with "Rejected" means the next statement must fail.
-- =========================================================================
SET LINESIZE 200
SET PAGESIZE 100
SET LONG 4000
SET LONGCHUNKSIZE 4000
COLUMN log_id          FORMAT 99999
COLUMN table_name      FORMAT A10
COLUMN record_id       FORMAT A9
COLUMN operation_type  FORMAT A14
COLUMN executed_by     FORMAT A11
COLUMN old_values      FORMAT A70

-- Setup: a loan for customer 201, a customer without loans, and an empty account for each
ROLLBACK;
INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Approval_Status, Customer_ID)
VALUES (990001, 10000, 7.5, 24, 'APPROVED', 201);
INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth)
VALUES (990001, 'Demo', 'Customer', DATE '1995-06-15');
INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Branch_ID)
VALUES (990001, 'ACC-DEMO-1', 'SAVINGS', 0, 1);
INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Branch_ID)
VALUES (990002, 'ACC-DEMO-2', 'SAVINGS', 0, 1);
INSERT INTO Customer_Account (Customer_ID, Account_ID) VALUES (201, 990001);
INSERT INTO Customer_Account (Customer_ID, Account_ID) VALUES (990001, 990002);

-- 2.1 A transaction cannot be changed after it happened
-- Rejected, ORA-20001
UPDATE Bank_Transaction SET Amount = 1 WHERE Transaction_ID = 701;
-- Rejected, ORA-20002
DELETE FROM Bank_Transaction WHERE Transaction_ID = 701;

-- 2.2 Deleting accounts
-- Rejected, ORA-20003: account 1002 still has a balance
DELETE FROM Account WHERE Account_ID = 1002;
-- Rejected, ORA-20004: account 990001 is empty, but its owner has an unpaid loan
DELETE FROM Account WHERE Account_ID = 990001;
-- Accepted: account 990002 is empty and its owner has no loans
DELETE FROM Customer_Account WHERE Account_ID = 990002;
DELETE FROM Account WHERE Account_ID = 990002;

-- 2.3 Every transaction checks and updates the balances
SELECT Account_ID, Balance FROM Account WHERE Account_ID IN (1001, 1002) ORDER BY Account_ID;
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Type, Amount, Sender_Account_ID)
VALUES (990001, 'DEPOSIT', 5000, 1001);
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Type, Amount, Sender_Account_ID)
VALUES (990002, 'WITHDRAWAL', 500, 1001);
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Type, Amount, Sender_Account_ID, Receiver_Account_ID)
VALUES (990003, 'TRANSFER', 700, 1001, 1002);
SELECT Account_ID, Balance FROM Account WHERE Account_ID IN (1001, 1002) ORDER BY Account_ID;
-- Rejected, ORA-20008: more than the balance
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Type, Amount, Sender_Account_ID)
VALUES (990004, 'WITHDRAWAL', 99999999, 1001);

-- 2.4 Loan payments: Remaining_Balance is not sent, the trigger calculates it
INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Amount)
VALUES (990001, 990001, 201, 1001, 1000);
INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Amount)
VALUES (990002, 990001, 201, 1001, 1500);
SELECT Payment_ID, Loan_ID, Payment_Amount, Remaining_Balance
FROM Loan_Payment
WHERE Loan_ID = 990001
ORDER BY Payment_ID;
SELECT Account_ID, Balance FROM Account WHERE Account_ID = 1001;
-- Rejected, ORA-20011: more than the remaining loan
INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Amount)
VALUES (990003, 990001, 201, 1001, 9000);

-- 2.5 Insert, update and delete one account, then read its audit log
INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Branch_ID)
VALUES (990003, 'ACC-DEMO-3', 'SAVINGS', 0, 1);
UPDATE Account SET Account_Type = 'CHECKING' WHERE Account_ID = 990003;
DELETE FROM Account WHERE Account_ID = 990003;
SELECT
    Log_ID,
    Table_Name,
    Record_ID,
    Operation_Type,
    TO_CHAR(Operation_Date, 'YYYY-MM-DD HH24:MI:SS') AS operation_time,
    Executed_By,
    Old_Values
FROM Audit_Log
WHERE Record_ID = '990003'
ORDER BY Log_ID;

-- 2.6 All changes made to account 1001, newest first
@@06_account_history.sql

ROLLBACK;
