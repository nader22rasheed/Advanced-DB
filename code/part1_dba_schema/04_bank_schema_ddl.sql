-- =========================================================================
-- Part 1 - Task 1.9 (DML): Sample Seed Data for Bank Management System
-- Run as HOMEWORKU (orcl_homeworku)
-- =========================================================================

-- 1. Branch
INSERT INTO Branch (Branch_ID, Branch_Code, Address, Phone) VALUES (1, 'DM-001', 'Damascus - Central - Al-Malki St', '+963-11-3310001');
INSERT INTO Branch (Branch_ID, Branch_Code, Address, Phone) VALUES (2, 'DM-002', 'Damascus - Central - Mezzeh Highway', '+963-11-6120002');
INSERT INTO Branch (Branch_ID, Branch_Code, Address, Phone) VALUES (3, 'AL-001', 'Aleppo - North - Al-Aziziyah', '+963-21-2240003');
INSERT INTO Branch (Branch_ID, Branch_Code, Address, Phone) VALUES (4, 'LT-001', 'Latakia - Coast - Corniche St', '+963-41-4250004');

-- 2. Employee
INSERT INTO Employee (Employee_ID, First_Name, Last_Name, Position, Branch_ID) VALUES (101, 'Sami', 'Haddad', 'Branch Manager', 1);
INSERT INTO Employee (Employee_ID, First_Name, Last_Name, Position, Branch_ID) VALUES (102, 'Rana', 'Khoury', 'Senior Teller', 2);
INSERT INTO Employee (Employee_ID, First_Name, Last_Name, Position, Branch_ID) VALUES (103, 'Tariq', 'Mansour', 'Loan Officer', 3);
INSERT INTO Employee (Employee_ID, First_Name, Last_Name, Position, Branch_ID) VALUES (104, 'Dima', 'Nasser', 'Customer Service', 4);

-- 3. Customer
INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
VALUES (201, 'Ahmad', 'Al-Khatib', TO_DATE('1994-05-12', 'YYYY-MM-DD'), 'Damascus, Al-Malki', '+963-933-111001', 'ahmad.khatib@bankmail.com');

INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
VALUES (202, 'Lina', 'Darwish', TO_DATE('1986-11-20', 'YYYY-MM-DD'), 'Damascus, Mezzeh', '+963-944-111002', 'lina.darwish@bankmail.com');

INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
VALUES (203, 'Omar', 'Saleh', TO_DATE('1978-03-08', 'YYYY-MM-DD'), 'Aleppo, Al-Aziziyah', '+963-955-111003', 'omar.saleh@bankmail.com');

INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
VALUES (204, 'Maya', 'Hassan', TO_DATE('1999-08-17', 'YYYY-MM-DD'), 'Latakia, Corniche', '+963-966-111004', 'maya.hassan@bankmail.com');

INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
VALUES (205, 'Karim', 'Youssef', TO_DATE('1990-01-25', 'YYYY-MM-DD'), 'Damascus, Abu Rummaneh', '+963-988-111005', 'karim.youssef@bankmail.com');

-- 4. External_Customer
INSERT INTO External_Customer (ECustomer_ID, First_Name, Last_Name, Bank_Name, IBAN_Number, Account_Number)
VALUES (301, 'Fadi', 'Nassar', 'Commercial Bank of Syria', 'SY42CBS000100200300400501', 'CBS-880011');

INSERT INTO External_Customer (ECustomer_ID, First_Name, Last_Name, Bank_Name, IBAN_Number, Account_Number)
VALUES (302, 'Nour', 'Al-Ali', 'Byblos Bank Syria', 'SY89BBS000500600700800902', 'BBS-770022');

-- 5. Account (Includes Account 1001 for Task 2.6 and zero-balance Account 1005 for Task 2.2)
INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
VALUES (1001, 'ACC-2026-1001', 'SAVINGS', 5000.00, TO_DATE('2025-01-10', 'YYYY-MM-DD'), 1);

INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
VALUES (1002, 'ACC-2026-1002', 'CHECKING', 12000.00, TO_DATE('2025-02-14', 'YYYY-MM-DD'), 2);

INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
VALUES (1003, 'ACC-2026-1003', 'BUSINESS', 8500.00, TO_DATE('2025-03-20', 'YYYY-MM-DD'), 3);

INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
VALUES (1004, 'ACC-2026-1004', 'SAVINGS', 3200.00, TO_DATE('2025-06-05', 'YYYY-MM-DD'), 4);

INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
VALUES (1005, 'ACC-2026-1005', 'CHECKING', 0.00, TO_DATE('2026-01-05', 'YYYY-MM-DD'), 1);

-- 6. Customer_Account (Account 1003 is a joint account shared by Customers 203 and 204)
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (201, 1001, 100.00);
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (202, 1002, 100.00);
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (203, 1003, 60.00);
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (204, 1003, 40.00);
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (204, 1004, 100.00);
INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share) VALUES (205, 1005, 100.00);

-- 7. Card
INSERT INTO Card (Card_ID, Card_Number, Card_Type, Expiration_Date, CVV_Code, Issue_Date, Card_Status, Account_ID, Customer_ID)
VALUES (401, '4532010010014001', 'DEBIT', TO_DATE('2028-01-10', 'YYYY-MM-DD'), '412', TO_DATE('2025-01-10', 'YYYY-MM-DD'), 'ACTIVE', 1001, 201);

INSERT INTO Card (Card_ID, Card_Number, Card_Type, Expiration_Date, CVV_Code, Issue_Date, Card_Status, Account_ID, Customer_ID)
VALUES (402, '5412020020024002', 'CREDIT', TO_DATE('2028-03-15', 'YYYY-MM-DD'), '839', TO_DATE('2025-03-15', 'YYYY-MM-DD'), 'ACTIVE', 1002, 202);

INSERT INTO Card (Card_ID, Card_Number, Card_Type, Expiration_Date, CVV_Code, Issue_Date, Card_Status, Account_ID, Customer_ID)
VALUES (403, '5412040040044003', 'CREDIT', TO_DATE('2027-06-01', 'YYYY-MM-DD'), '275', TO_DATE('2024-06-01', 'YYYY-MM-DD'), 'ACTIVE', 1004, 204);

-- 8. Loan
INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Application_Date, Approval_Status, Customer_ID)
VALUES (501, 10000.00, 7.50, 24, TO_DATE('2026-01-15', 'YYYY-MM-DD'), 'APPROVED', 201);

INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Application_Date, Approval_Status, Customer_ID)
VALUES (502, 25000.00, 8.25, 36, TO_DATE('2026-02-01', 'YYYY-MM-DD'), 'APPROVED', 202);

INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Application_Date, Approval_Status, Customer_ID)
VALUES (503, 5000.00, 6.00, 12, TO_DATE('2025-04-10', 'YYYY-MM-DD'), 'PAID', 203);

-- 9. Loan_Payment
INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Date, Payment_Amount, Remaining_Balance, Payment_Status, Late_Fee, Account_Cut_Off_Date)
VALUES (601, 501, 201, 1001, TO_DATE('2026-02-15', 'YYYY-MM-DD'), 1000.00, 9000.00, 'COMPLETED', NULL, TO_DATE('2026-02-20', 'YYYY-MM-DD'));

INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Date, Payment_Amount, Remaining_Balance, Payment_Status, Late_Fee, Account_Cut_Off_Date)
VALUES (602, 502, 202, 1002, TO_DATE('2026-03-10', 'YYYY-MM-DD'), 2500.00, 22500.00, 'LATE', 150.00, TO_DATE('2026-03-01', 'YYYY-MM-DD'));

INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Date, Payment_Amount, Remaining_Balance, Payment_Status, Late_Fee, Account_Cut_Off_Date)
VALUES (603, 503, 203, 1003, TO_DATE('2026-04-10', 'YYYY-MM-DD'), 5000.00, 0.00, 'COMPLETED', 0.00, TO_DATE('2026-04-15', 'YYYY-MM-DD'));

-- 10. Bank_Transaction
-- Branch deposit
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description, Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
VALUES (701, TO_DATE('2026-01-20', 'YYYY-MM-DD'), 'DEPOSIT', 1500.00, 'Initial cash deposit at branch', 1001, NULL, NULL, NULL, 101);

-- ATM withdrawal (with Card, without Employee)
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description, Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
VALUES (702, TO_DATE('2026-02-05', 'YYYY-MM-DD'), 'WITHDRAWAL', 300.00, 'ATM cash withdrawal', 1001, NULL, NULL, 401, NULL);

-- Internal transfer between two bank accounts
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description, Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
VALUES (703, TO_DATE('2026-03-12', 'YYYY-MM-DD'), 'TRANSFER', 500.00, 'Internal transfer to account 1002', 1001, 1002, NULL, NULL, 102);

-- External transfer to an external bank customer
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description, Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
VALUES (704, TO_DATE('2026-04-02', 'YYYY-MM-DD'), 'TRANSFER', 1200.00, 'External wire transfer via IBAN', 1003, NULL, 301, NULL, 103);

-- Deposit with card and employee
INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description, Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
VALUES (705, TO_DATE('2026-05-18', 'YYYY-MM-DD'), 'DEPOSIT', 2000.00, 'Branch card deposit', 1004, NULL, NULL, 403, 104);

COMMIT;


-- for making sure that the data is inserted correctly, you can run the following SELECT statements to verify the inserted data:
SELECT 'BRANCH' AS table_name, COUNT(*) AS row_count FROM Branch
UNION ALL SELECT 'EMPLOYEE', COUNT(*) FROM Employee
UNION ALL SELECT 'CUSTOMER', COUNT(*) FROM Customer
UNION ALL SELECT 'EXTERNAL_CUSTOMER', COUNT(*) FROM External_Customer
UNION ALL SELECT 'ACCOUNT', COUNT(*) FROM Account
UNION ALL SELECT 'CUSTOMER_ACCOUNT', COUNT(*) FROM Customer_Account
UNION ALL SELECT 'CARD', COUNT(*) FROM Card
UNION ALL SELECT 'LOAN', COUNT(*) FROM Loan
UNION ALL SELECT 'LOAN_PAYMENT', COUNT(*) FROM Loan_Payment
UNION ALL SELECT 'BANK_TRANSACTION', COUNT(*) FROM Bank_Transaction;