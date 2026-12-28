-- =========================================================================
-- Part 3 - Task 3.4: Star Schema Tables
-- Run as HOMEWORKU -> stored automatically in HOMEWORKTS
-- =========================================================================

-- 1. Time dimension: one row per day
--    time_key has the form YYYYMMDD, e.g. 20260215, so the keys sort by date
CREATE TABLE timeDimension (
    time_key  NUMBER(8) NOT NULL,
    full_date DATE      NOT NULL,
    month     NUMBER(2) NOT NULL,
    quarter   NUMBER(1) NOT NULL,
    year      NUMBER(4) NOT NULL,
    CONSTRAINT pk_time_dim    PRIMARY KEY (time_key),
    CONSTRAINT uq_time_date   UNIQUE (full_date),
    CONSTRAINT chk_time_month CHECK (month BETWEEN 1 AND 12),
    CONSTRAINT chk_time_qtr   CHECK (quarter BETWEEN 1 AND 4)
);

-- 2. Branch dimension: key 0 is the "Not applicable" row
CREATE TABLE branchDimension (
    branch_key  NUMBER(10)   NOT NULL,
    branch_id   NUMBER(10),
    branch_code VARCHAR2(20) NOT NULL,
    city        VARCHAR2(50) NOT NULL,
    region      VARCHAR2(50) NOT NULL,
    valid_from  DATE         NOT NULL,
    valid_to    DATE,
    CONSTRAINT pk_branch_dim    PRIMARY KEY (branch_key),
    CONSTRAINT chk_branch_dates CHECK (valid_to >= valid_from)
);

-- 3. Account dimension
CREATE TABLE accountDimension (
    account_key    NUMBER(10)   NOT NULL,
    account_id     NUMBER(10)   NOT NULL,
    account_number VARCHAR2(30) NOT NULL,
    account_type   VARCHAR2(30) NOT NULL,
    opening_date   DATE         NOT NULL,
    valid_from     DATE         NOT NULL,
    valid_to       DATE,
    CONSTRAINT pk_account_dim    PRIMARY KEY (account_key),
    CONSTRAINT chk_account_dates CHECK (valid_to >= valid_from)
);

-- 4. Customer dimension
CREATE TABLE customerDimension (
    customer_key  NUMBER(10)    NOT NULL,
    customer_id   NUMBER(10)    NOT NULL,
    full_name     VARCHAR2(101) NOT NULL,
    date_of_birth DATE          NOT NULL,
    age_group     VARCHAR2(20)  NOT NULL,
    valid_from    DATE          NOT NULL,
    valid_to      DATE,
    CONSTRAINT pk_customer_dim    PRIMARY KEY (customer_key),
    CONSTRAINT chk_customer_dates CHECK (valid_to >= valid_from)
);

-- 5. Movement type dimension: fixed values
CREATE TABLE movementTypeDimension (
    movement_type_key NUMBER(2)    NOT NULL,
    type_name         VARCHAR2(20) NOT NULL,
    category          VARCHAR2(20) NOT NULL,
    CONSTRAINT pk_type_dim       PRIMARY KEY (movement_type_key),
    CONSTRAINT uq_type_name      UNIQUE (type_name),
    CONSTRAINT chk_type_name     CHECK (type_name IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER', 'LOAN_PAYMENT')),
    CONSTRAINT chk_type_category CHECK (category IN ('TRANSACTION', 'LOAN_PAYMENT'))
);

-- 6. Loan dimension: key 0 is the "Not applicable" row, so the loan columns can be empty
CREATE TABLE loanDimension (
    loan_key      NUMBER(10) NOT NULL,
    loan_id       NUMBER(10),
    loan_amount   NUMBER(15, 2),
    interest_rate NUMBER(5, 2),
    term_months   NUMBER(5),
    valid_from    DATE NOT NULL,
    valid_to      DATE,
    CONSTRAINT pk_loan_dim    PRIMARY KEY (loan_key),
    CONSTRAINT chk_loan_dates CHECK (valid_to >= valid_from)
);

-- 7. Fact table: one row per money movement
--    Level 1: RANGE on time_key (quarters). Level 2: LIST on account_branch_key.
--    Branch keys: 1 = DM-001, 2 = DM-002, 3 = AL-001, 4 = LT-001
CREATE TABLE movementFact (
    movement_key          NUMBER(12) NOT NULL,
    customer_key          NUMBER(10) NOT NULL,
    movement_type_key     NUMBER(2)  NOT NULL,
    loan_key              NUMBER(10) NOT NULL,
    time_key              NUMBER(8)  NOT NULL,
    account_key           NUMBER(10) NOT NULL,
    account_branch_key    NUMBER(10) NOT NULL,
    processing_branch_key NUMBER(10) NOT NULL,
    customer_estimated    CHAR(1)       DEFAULT 'N' NOT NULL,
    transaction_amount    NUMBER(15, 2) DEFAULT 0   NOT NULL,
    payment_amount        NUMBER(15, 2) DEFAULT 0   NOT NULL,
    late_fee              NUMBER(10, 2) DEFAULT 0   NOT NULL,
    CONSTRAINT pk_movement_fact    PRIMARY KEY (movement_key),
    CONSTRAINT fk_fact_customer    FOREIGN KEY (customer_key)          REFERENCES customerDimension (customer_key),
    CONSTRAINT fk_fact_type        FOREIGN KEY (movement_type_key)     REFERENCES movementTypeDimension (movement_type_key),
    CONSTRAINT fk_fact_loan        FOREIGN KEY (loan_key)              REFERENCES loanDimension (loan_key),
    CONSTRAINT fk_fact_time        FOREIGN KEY (time_key)              REFERENCES timeDimension (time_key),
    CONSTRAINT fk_fact_account     FOREIGN KEY (account_key)           REFERENCES accountDimension (account_key),
    CONSTRAINT fk_fact_acc_branch  FOREIGN KEY (account_branch_key)    REFERENCES branchDimension (branch_key),
    CONSTRAINT fk_fact_proc_branch FOREIGN KEY (processing_branch_key) REFERENCES branchDimension (branch_key),
    CONSTRAINT chk_fact_estimated  CHECK (customer_estimated IN ('Y', 'N')),
    CONSTRAINT chk_fact_amounts    CHECK (
        (loan_key = 0 AND transaction_amount > 0 AND payment_amount = 0 AND late_fee = 0)
        OR
        (loan_key <> 0 AND transaction_amount = 0 AND payment_amount > 0 AND late_fee >= 0)
    )
)
STORAGE (INITIAL 64K NEXT 64K)
PARTITION BY RANGE (time_key)
SUBPARTITION BY LIST (account_branch_key)
SUBPARTITION TEMPLATE (
    SUBPARTITION dm001 VALUES (1),
    SUBPARTITION dm002 VALUES (2),
    SUBPARTITION al001 VALUES (3),
    SUBPARTITION lt001 VALUES (4),
    SUBPARTITION other VALUES (DEFAULT)
)
(
    PARTITION before_2026 VALUES LESS THAN (20260101),
    PARTITION q1_2026     VALUES LESS THAN (20260401),
    PARTITION q2_2026     VALUES LESS THAN (20260701),
    PARTITION q3_2026     VALUES LESS THAN (20261001),
    PARTITION q4_2026     VALUES LESS THAN (20270101),
    PARTITION after_2026  VALUES LESS THAN (MAXVALUE)
);
