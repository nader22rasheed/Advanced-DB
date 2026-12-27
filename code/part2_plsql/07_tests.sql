-- =========================================================================
-- Part 2 - Tests for tasks 2.1 to 2.5 (2.6 is a query, shown in 08_demo.sql)
-- Run as HOMEWORKU (orcl_homeworku) with "Run Script" (F5)
-- The tests insert their own rows (IDs from 990001) and roll them back at the
-- start and the end, so the result does not depend on the stored data.
-- =========================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET LINESIZE 220

ROLLBACK;

DECLARE
    v_passed PLS_INTEGER := 0;
    v_failed PLS_INTEGER := 0;

    PROCEDURE report (p_name VARCHAR2, p_ok BOOLEAN, p_detail VARCHAR2 DEFAULT NULL) IS
    BEGIN
        IF p_ok THEN
            v_passed := v_passed + 1;
            DBMS_OUTPUT.PUT_LINE('PASS  ' || p_name || '  ' || p_detail);
        ELSE
            v_failed := v_failed + 1;
            DBMS_OUTPUT.PUT_LINE('FAIL  ' || p_name || '  ' || p_detail);
        END IF;
    END;

    -- The statement must be rejected with exactly this error number
    PROCEDURE expect_error (p_name VARCHAR2, p_code NUMBER, p_sql VARCHAR2) IS
    BEGIN
        SAVEPOINT before_statement;
        EXECUTE IMMEDIATE p_sql;
        ROLLBACK TO before_statement;
        report(p_name, FALSE, 'statement was accepted');
    EXCEPTION
        WHEN OTHERS THEN
            report(p_name, SQLCODE = p_code, SUBSTR(SQLERRM, 1, INSTR(SQLERRM || CHR(10), CHR(10)) - 1));
    END;

    PROCEDURE expect_number (p_name VARCHAR2, p_expected NUMBER, p_query VARCHAR2) IS
        v_actual NUMBER;
    BEGIN
        EXECUTE IMMEDIATE p_query INTO v_actual;
        report(p_name, NVL(v_actual = p_expected, FALSE), 'expected ' || p_expected || ', got ' || v_actual);
    END;

    PROCEDURE expect_balance (p_name VARCHAR2, p_account NUMBER, p_expected NUMBER) IS
    BEGIN
        expect_number(p_name, p_expected, 'SELECT Balance FROM Account WHERE Account_ID = ' || p_account);
    END;

    PROCEDURE add_customer (p_id NUMBER) IS
    BEGIN
        INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth)
        VALUES (p_id, 'Test', 'Customer', DATE '1990-01-01');
    END;

    PROCEDURE add_loan (p_id NUMBER, p_customer NUMBER, p_amount NUMBER, p_status VARCHAR2) IS
    BEGIN
        INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Approval_Status, Customer_ID)
        VALUES (p_id, p_amount, 5, 12, p_status, p_customer);
    END;

    PROCEDURE add_account (p_id NUMBER, p_owner NUMBER, p_balance NUMBER) IS
    BEGIN
        INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Branch_ID)
        VALUES (p_id, 'TEST-' || p_id, 'SAVINGS', p_balance, 990001);
        INSERT INTO Customer_Account (Customer_ID, Account_ID)
        VALUES (p_owner, p_id);
    END;

    PROCEDURE add_tx (p_id NUMBER, p_type VARCHAR2, p_amount NUMBER, p_sender NUMBER,
                      p_receiver NUMBER DEFAULT NULL, p_external NUMBER DEFAULT NULL) IS
    BEGIN
        INSERT INTO Bank_Transaction
            (Transaction_ID, Transaction_Type, Amount, Description,
             Sender_Account_ID, Receiver_Account_ID, ECustomer_ID)
        VALUES (p_id, p_type, p_amount, 'Part 2 test', p_sender, p_receiver, p_external);
    END;

    FUNCTION tx_sql (p_type VARCHAR2, p_amount NUMBER, p_sender NUMBER, p_receiver VARCHAR2 DEFAULT 'NULL')
    RETURN VARCHAR2 IS
    BEGIN
        RETURN 'INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Type, Amount,'
            || ' Sender_Account_ID, Receiver_Account_ID) VALUES (990099, ''' || p_type || ''', '
            || p_amount || ', ' || p_sender || ', ' || p_receiver || ')';
    END;

    -- Sends a wrong Remaining_Balance on purpose: the trigger must replace it
    FUNCTION pay_sql (p_id NUMBER, p_loan NUMBER, p_customer NUMBER, p_account NUMBER, p_amount NUMBER)
    RETURN VARCHAR2 IS
    BEGIN
        RETURN 'INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID,'
            || ' Payment_Amount, Remaining_Balance) VALUES (' || p_id || ', ' || p_loan || ', '
            || p_customer || ', ' || p_account || ', ' || p_amount || ', 999999)';
    END;
BEGIN
    -- Customers 990001 and 990002 have unpaid loans, 990003 has only a paid one
    INSERT INTO Branch (Branch_ID, Branch_Code, Address)
    VALUES (990001, 'TEST-990001', 'Test branch');
    INSERT INTO External_Customer (ECustomer_ID, First_Name, Last_Name, Bank_Name, IBAN_Number, Account_Number)
    VALUES (990001, 'Test', 'External', 'Test Bank', 'TEST-990001', 'TEST-990001');
    add_customer(990001);
    add_customer(990002);
    add_customer(990003);
    add_loan(990001, 990001, 10000, 'APPROVED');
    add_loan(990002, 990002, 25000, 'APPROVED');
    add_loan(990003, 990003, 5000, 'PAID');
    add_account(990001, 990001, 5000);
    add_account(990002, 990002, 11000);
    add_account(990003, 990003, 0);
    add_account(990004, 990001, 0);
    add_tx(990001, 'DEPOSIT', 1000, 990002);

    DBMS_OUTPUT.PUT_LINE('--- 2.1 Transactions are immutable');
    expect_error('update a transaction', -20001, 'UPDATE Bank_Transaction SET Amount = 1 WHERE Transaction_ID = 990001');
    expect_error('delete a transaction', -20002, 'DELETE FROM Bank_Transaction WHERE Transaction_ID = 990001');

    DBMS_OUTPUT.PUT_LINE('--- 2.2 Account deletion');
    expect_error('delete an account with a positive balance', -20003, 'DELETE FROM Account WHERE Account_ID = 990002');
    expect_error('delete an empty account whose owner has a loan', -20004, 'DELETE FROM Account WHERE Account_ID = 990004');
    expect_error('unlink that owner first to get around the check', -20005, 'DELETE FROM Customer_Account WHERE Account_ID = 990004');

    SAVEPOINT before_close;
    DELETE FROM Customer_Account WHERE Account_ID = 990003;
    DELETE FROM Account WHERE Account_ID = 990003;
    expect_number('delete an empty account without unpaid loans', 0, 'SELECT COUNT(*) FROM Account WHERE Account_ID = 990003');
    ROLLBACK TO before_close;

    DBMS_OUTPUT.PUT_LINE('--- 2.3 Transactions move the balances (990001 starts at 5000, 990002 at 12000)');
    add_tx(990002, 'DEPOSIT', 1000, 990001);
    expect_balance('deposit 1000', 990001, 6000);
    add_tx(990003, 'WITHDRAWAL', 500, 990001);
    expect_balance('withdraw 500', 990001, 5500);
    add_tx(990004, 'TRANSFER', 700, 990001, p_receiver => 990002);
    expect_balance('transfer 700: sender', 990001, 4800);
    expect_balance('transfer 700: receiver', 990002, 12700);
    add_tx(990005, 'TRANSFER', 200, 990001, p_external => 990001);
    expect_balance('external transfer 200', 990001, 4600);
    expect_error('withdraw more than the balance', -20008, tx_sql('WITHDRAWAL', 4600.01, 990001));
    expect_error('transfer more than the balance', -20008, tx_sql('TRANSFER', 4600.01, 990001, '990002'));
    expect_error('transfer without a receiver', -20006, tx_sql('TRANSFER', 10, 990001));
    expect_error('deposit with a receiver', -20007, tx_sql('DEPOSIT', 10, 990001, '990002'));
    expect_error('negative amount', -2290, tx_sql('DEPOSIT', -10, 990001));
    expect_balance('rejected operations changed nothing: sender', 990001, 4600);
    expect_balance('rejected operations changed nothing: receiver', 990002, 12700);

    DBMS_OUTPUT.PUT_LINE('--- 2.4 Loan payments (loan 990001: 10000, paid in parts of 1000 and 1500)');
    EXECUTE IMMEDIATE pay_sql(990001, 990001, 990001, 990001, 1000);
    EXECUTE IMMEDIATE pay_sql(990002, 990001, 990001, 990001, 1500);
    expect_number('remaining balance is calculated', 7500, 'SELECT Remaining_Balance FROM Loan_Payment WHERE Payment_ID = 990002');
    expect_balance('both installments deducted from the account', 990001, 2100);
    expect_error('payment larger than the account balance', -20008, pay_sql(990003, 990001, 990001, 990001, 2100.01));
    expect_error('payment larger than the remaining loan', -20011, pay_sql(990003, 990001, 990001, 990001, 7500.01));
    expect_error('payment on a loan already paid', -20009, pay_sql(990003, 990003, 990003, 990003, 10));
    expect_error('payment from another customer''s account', -20010, pay_sql(990003, 990001, 990001, 990002, 10));
    expect_error('negative payment', -2290, pay_sql(990003, 990001, 990001, 990001, -10));
    expect_balance('rejected payments changed nothing', 990001, 2100);

    add_tx(990006, 'DEPOSIT', 20000, 990002);
    EXECUTE IMMEDIATE pay_sql(990004, 990002, 990002, 990002, 25000);
    expect_number('final payment marks the loan PAID', 1,
        'SELECT COUNT(*) FROM Loan WHERE Loan_ID = 990002 AND Approval_Status = ''PAID''');
    expect_balance('final payment deducted from the account', 990002, 7700);

    DBMS_OUTPUT.PUT_LINE('--- 2.5 Audit log');
    UPDATE Account SET Account_Number = 'A"B\C' WHERE Account_ID = 990004;
    UPDATE Account SET Balance = 0.5 WHERE Account_ID = 990004;
    UPDATE Account SET Balance = 0 WHERE Account_ID = 990004;
    expect_number('insert is logged without old values', 1,
        'SELECT COUNT(*) FROM Audit_Log WHERE Record_ID = ''990004'' AND Operation_Type = ''INSERT'' AND Old_Values IS NULL');
    expect_number('quotes and backslashes are escaped', 2,
        'SELECT COUNT(*) FROM Audit_Log WHERE Record_ID = ''990004'' AND Old_Values LIKE ''%"Account_Number":"A\"B\\C"%''');
    expect_number('decimals keep their leading zero', 1,
        'SELECT COUNT(*) FROM Audit_Log WHERE Record_ID = ''990004'' AND Old_Values LIKE ''%"Balance":0.50,%''');
    expect_number('user and time are recorded', 4,
        'SELECT COUNT(*) FROM Audit_Log WHERE Record_ID = ''990004'' AND Executed_By = USER AND Operation_Date IS NOT NULL');

    DBMS_OUTPUT.PUT_LINE('=== ' || v_passed || ' passed, ' || v_failed || ' failed');
END;
/

ROLLBACK;
