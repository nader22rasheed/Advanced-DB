-- =========================================================================
-- SECTION A: Run as SYSTEM (orcl_system)
-- =========================================================================

-- Enable resource limits so IDLE_TIME and SESSIONS_PER_USER are enforced
ALTER SYSTEM SET RESOURCE_LIMIT = TRUE SCOPE = BOTH;

-- Part 1 - Task 1.4: Create security profile homeworkpf
CREATE PROFILE homeworkpf LIMIT
  PASSWORD_LIFE_TIME    30
  FAILED_LOGIN_ATTEMPTS 3
  PASSWORD_LOCK_TIME    1
  IDLE_TIME             15
  SESSIONS_PER_USER     2;

-- Part 1 - Task 1.5: Create user homeworku with 100 MB quota on homeworkts
CREATE USER homeworku
  IDENTIFIED BY Homework123
  DEFAULT TABLESPACE homeworkts
  TEMPORARY TABLESPACE temp
  QUOTA 100M ON homeworkts
  PROFILE homeworkpf;

GRANT CREATE SESSION, CREATE TABLE TO homeworku;

-- Part 1 - Task 1.6: Create reference schema, table, and role
CREATE USER bank_ref
  IDENTIFIED BY BankRef123
  DEFAULT TABLESPACE users
  TEMPORARY TABLESPACE temp
  QUOTA 10M ON users;

GRANT CREATE SESSION, CREATE TABLE TO bank_ref;

CREATE TABLE bank_ref.exchange_rates (
    currency_code VARCHAR2(3) PRIMARY KEY,
    rate_to_usd   NUMBER(10, 4) NOT NULL
) TABLESPACE users;

INSERT INTO bank_ref.exchange_rates VALUES ('EUR', 1.0850);
INSERT INTO bank_ref.exchange_rates VALUES ('GBP', 1.2700);
COMMIT;

CREATE ROLE homework_role;
GRANT CREATE SESSION, CREATE ANY INDEX TO homework_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON bank_ref.exchange_rates TO homework_role;
GRANT homework_role TO homeworku;

-- =========================================================================
-- SECTION B: Verification Queries - Run as HOMEWORKU (orcl_homeworku)
-- =========================================================================

SELECT USER AS current_user FROM dual;
SELECT * FROM session_roles;

-- Test SELECT and DML privileges on another schema's table
SELECT * FROM bank_ref.exchange_rates;
INSERT INTO bank_ref.exchange_rates VALUES ('JOD', 1.4100);
UPDATE bank_ref.exchange_rates SET rate_to_usd = 1.4104 WHERE currency_code = 'JOD';
DELETE FROM bank_ref.exchange_rates WHERE currency_code = 'JOD';
COMMIT;

-- Test CREATE ANY INDEX privilege on another schema's table
CREATE INDEX idx_exchange_rate_val ON bank_ref.exchange_rates(rate_to_usd);

SELECT index_name, table_owner, table_name, status
FROM user_indexes
WHERE index_name = 'IDX_EXCHANGE_RATE_VAL';