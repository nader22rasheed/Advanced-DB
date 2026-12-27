-- =========================================================================
-- Part 1 - Task 1.9 (DDL): Bank Management System Schema
-- Run as HOMEWORKU (orcl_homeworku) -> stored automatically in HOMEWORKTS
-- =========================================================================

-- 1. Branch
CREATE TABLE Branch (
    Branch_ID   NUMBER(10)    NOT NULL,
    Branch_Code VARCHAR2(20)  NOT NULL,
    Address     VARCHAR2(200) NOT NULL,
    Phone       VARCHAR2(25),
    CONSTRAINT pk_branch      PRIMARY KEY (Branch_ID),
    CONSTRAINT uq_branch_code UNIQUE (Branch_Code)
);

-- 2. Employee
CREATE TABLE Employee (
    Employee_ID NUMBER(10)   NOT NULL,
    First_Name  VARCHAR2(50) NOT NULL,
    Last_Name   VARCHAR2(50) NOT NULL,
    Position    VARCHAR2(50) NOT NULL,
    Branch_ID   NUMBER(10)   NOT NULL,
    CONSTRAINT pk_employee   PRIMARY KEY (Employee_ID),
    CONSTRAINT fk_emp_branch FOREIGN KEY (Branch_ID) REFERENCES Branch (Branch_ID)
);

-- 3. Customer
CREATE TABLE Customer (
    Customer_ID   NUMBER(10)    NOT NULL,
    First_Name    VARCHAR2(50)  NOT NULL,
    Last_Name     VARCHAR2(50)  NOT NULL,
    Date_of_Birth DATE          NOT NULL,
    Address       VARCHAR2(200),
    Phone         VARCHAR2(25),
    Email         VARCHAR2(100),
    CONSTRAINT pk_customer   PRIMARY KEY (Customer_ID),
    CONSTRAINT uq_cust_email UNIQUE (Email)
);

-- 4. External_Customer
CREATE TABLE External_Customer (
    ECustomer_ID   NUMBER(10)    NOT NULL,
    First_Name     VARCHAR2(50)  NOT NULL,
    Last_Name      VARCHAR2(50)  NOT NULL,
    Bank_Name      VARCHAR2(100) NOT NULL,
    IBAN_Number    VARCHAR2(34)  NOT NULL,
    Account_Number VARCHAR2(30)  NOT NULL,
    CONSTRAINT pk_ext_customer PRIMARY KEY (ECustomer_ID),
    CONSTRAINT uq_ext_iban     UNIQUE (IBAN_Number)
);

-- 5. Account
CREATE TABLE Account (
    Account_ID     NUMBER(10)    NOT NULL,
    Account_Number VARCHAR2(30)  NOT NULL,
    Account_Type   VARCHAR2(30)  NOT NULL,
    Balance        NUMBER(15, 2) DEFAULT 0       NOT NULL,
    Opening_Date   DATE          DEFAULT SYSDATE NOT NULL,
    Branch_ID      NUMBER(10)    NOT NULL,
    CONSTRAINT pk_account      PRIMARY KEY (Account_ID),
    CONSTRAINT uq_acc_number   UNIQUE (Account_Number),
    CONSTRAINT fk_acc_branch   FOREIGN KEY (Branch_ID) REFERENCES Branch (Branch_ID),
    CONSTRAINT chk_acc_balance CHECK (Balance >= 0)
);

-- 6. Customer_Account (Many-to-Many Junction Table)
CREATE TABLE Customer_Account (
    Customer_ID     NUMBER(10)   NOT NULL,
    Account_ID      NUMBER(10)   NOT NULL,
    Ownership_Share NUMBER(5, 2) DEFAULT 100 NOT NULL,
    CONSTRAINT pk_cust_acc    PRIMARY KEY (Customer_ID, Account_ID),
    CONSTRAINT fk_ca_customer FOREIGN KEY (Customer_ID) REFERENCES Customer (Customer_ID),
    CONSTRAINT fk_ca_account  FOREIGN KEY (Account_ID)  REFERENCES Account (Account_ID),
    CONSTRAINT chk_ca_share   CHECK (Ownership_Share > 0 AND Ownership_Share <= 100)
);

-- 7. Card
CREATE TABLE Card (
    Card_ID         NUMBER(10)   NOT NULL,
    Card_Number     VARCHAR2(19) NOT NULL,
    Card_Type       VARCHAR2(30) NOT NULL,
    Expiration_Date DATE         NOT NULL,
    CVV_Code        VARCHAR2(4)  NOT NULL,
    Issue_Date      DATE         DEFAULT SYSDATE  NOT NULL,
    Card_Status     VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    Account_ID      NUMBER(10)   NOT NULL,
    Customer_ID     NUMBER(10)   NOT NULL,
    CONSTRAINT pk_card          PRIMARY KEY (Card_ID),
    CONSTRAINT uq_card_number   UNIQUE (Card_Number),
    CONSTRAINT fk_card_account  FOREIGN KEY (Account_ID)  REFERENCES Account (Account_ID),
    CONSTRAINT fk_card_customer FOREIGN KEY (Customer_ID) REFERENCES Customer (Customer_ID),
    CONSTRAINT chk_card_dates   CHECK (Expiration_Date > Issue_Date),
    CONSTRAINT chk_card_status  CHECK (Card_Status IN ('ACTIVE', 'BLOCKED', 'EXPIRED', 'CANCELLED'))
);

-- 8. Loan
CREATE TABLE Loan (
    Loan_ID          NUMBER(10)    NOT NULL,
    Loan_Amount      NUMBER(15, 2) NOT NULL,
    Interest_Rate    NUMBER(5, 2)  NOT NULL,
    Term             NUMBER(5)     NOT NULL,
    Application_Date DATE          DEFAULT SYSDATE   NOT NULL,
    Approval_Status  VARCHAR2(20)  DEFAULT 'PENDING' NOT NULL,
    Customer_ID      NUMBER(10)    NOT NULL,
    CONSTRAINT pk_loan          PRIMARY KEY (Loan_ID),
    CONSTRAINT fk_loan_customer FOREIGN KEY (Customer_ID) REFERENCES Customer (Customer_ID),
    CONSTRAINT chk_loan_amount  CHECK (Loan_Amount > 0),
    CONSTRAINT chk_loan_rate    CHECK (Interest_Rate >= 0),
    CONSTRAINT chk_loan_term    CHECK (Term > 0),
    CONSTRAINT chk_loan_status  CHECK (Approval_Status IN ('PENDING', 'APPROVED', 'REJECTED', 'PAID'))
);

-- 9. Loan_Payment
CREATE TABLE Loan_Payment (
    Payment_ID           NUMBER(10)    NOT NULL,
    Loan_ID              NUMBER(10)    NOT NULL,
    Customer_ID          NUMBER(10)    NOT NULL,
    Account_ID           NUMBER(10)    NOT NULL,
    Payment_Date         DATE          DEFAULT SYSDATE     NOT NULL,
    Payment_Amount       NUMBER(15, 2) NOT NULL,
    Remaining_Balance    NUMBER(15, 2) NOT NULL,
    Payment_Status       VARCHAR2(20)  DEFAULT 'COMPLETED' NOT NULL,
    Late_Fee             NUMBER(10, 2),
    Account_Cut_Off_Date DATE,
    CONSTRAINT pk_loan_payment PRIMARY KEY (Payment_ID),
    CONSTRAINT fk_lp_loan      FOREIGN KEY (Loan_ID)     REFERENCES Loan (Loan_ID),
    CONSTRAINT fk_lp_customer  FOREIGN KEY (Customer_ID) REFERENCES Customer (Customer_ID),
    CONSTRAINT fk_lp_account   FOREIGN KEY (Account_ID)  REFERENCES Account (Account_ID),
    CONSTRAINT chk_lp_amount   CHECK (Payment_Amount > 0),
    CONSTRAINT chk_lp_rem_bal  CHECK (Remaining_Balance >= 0),
    CONSTRAINT chk_lp_late_fee CHECK (Late_Fee IS NULL OR Late_Fee >= 0),
    CONSTRAINT chk_lp_status   CHECK (Payment_Status IN ('PENDING', 'COMPLETED', 'LATE', 'FAILED'))
);

-- 10. Bank_Transaction
CREATE TABLE Bank_Transaction (
    Transaction_ID      NUMBER(10)    NOT NULL,
    Transaction_Date    DATE          DEFAULT SYSDATE NOT NULL,
    Transaction_Type    VARCHAR2(20)  NOT NULL,
    Amount              NUMBER(15, 2) NOT NULL,
    Description         VARCHAR2(255),
    Sender_Account_ID   NUMBER(10)    NOT NULL,
    Receiver_Account_ID NUMBER(10),
    ECustomer_ID        NUMBER(10),
    Card_ID             NUMBER(10),
    Employee_ID         NUMBER(10),
    CONSTRAINT pk_bank_tx     PRIMARY KEY (Transaction_ID),
    CONSTRAINT fk_tx_sender   FOREIGN KEY (Sender_Account_ID)   REFERENCES Account (Account_ID),
    CONSTRAINT fk_tx_receiver FOREIGN KEY (Receiver_Account_ID) REFERENCES Account (Account_ID),
    CONSTRAINT fk_tx_ext_cust FOREIGN KEY (ECustomer_ID)        REFERENCES External_Customer (ECustomer_ID),
    CONSTRAINT fk_tx_card     FOREIGN KEY (Card_ID)             REFERENCES Card (Card_ID),
    CONSTRAINT fk_tx_employee FOREIGN KEY (Employee_ID)         REFERENCES Employee (Employee_ID),
    CONSTRAINT chk_tx_type    CHECK (Transaction_Type IN ('WITHDRAWAL', 'TRANSFER', 'DEPOSIT')),
    CONSTRAINT chk_tx_amount  CHECK (Amount > 0),
    CONSTRAINT chk_tx_target  CHECK (NOT (Receiver_Account_ID IS NOT NULL AND ECustomer_ID IS NOT NULL)),
    CONSTRAINT chk_tx_self    CHECK (Receiver_Account_ID IS NULL OR Receiver_Account_ID <> Sender_Account_ID)
);

-- =========================================================================
-- Verification Queries (Run as HOMEWORKU)
-- =========================================================================
SELECT table_name, tablespace_name, status
FROM user_tables
ORDER BY table_name;

SELECT table_name, constraint_type, COUNT(*) AS constraint_count
FROM user_constraints
GROUP BY table_name, constraint_type
ORDER BY table_name, constraint_type;
