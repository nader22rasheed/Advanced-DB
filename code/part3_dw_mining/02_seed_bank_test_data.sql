-- =========================================================================
-- Part 3 - Test data for the bank tables (generated, not real customers)
-- Run as HOMEWORKU, once, after 05_seed_data.sql and the Part 2 triggers
-- The Part 2 triggers stay enabled: they check and update every balance
-- NOTE: after COMMIT the transactions cannot be deleted (trigger of Part 2)
-- =========================================================================

DECLARE
    TYPE t_names IS TABLE OF VARCHAR2(50);
    TYPE t_customer IS RECORD (
        customer_id NUMBER, account_id NUMBER, branch_id NUMBER,
        income NUMBER, card_id NUMBER, loan_id NUMBER,
        monthly NUMBER, first_due DATE, risky BOOLEAN);
    TYPE t_customers IS TABLE OF t_customer INDEX BY PLS_INTEGER;
    TYPE t_late IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;

    c_customers CONSTANT PLS_INTEGER := 200;
    c_base      CONSTANT NUMBER      := 10000;   -- new IDs start after 10000

    v_first t_names := t_names('Ahmad', 'Lina', 'Omar', 'Maya', 'Karim', 'Rana', 'Yousef', 'Hala',
                               'Samer', 'Nour', 'Tariq', 'Dima', 'Bilal', 'Salma', 'Fadi', 'Rima');
    v_last  t_names := t_names('Haddad', 'Khoury', 'Mansour', 'Nasser', 'Saleh', 'Darwish', 'Hassan',
                               'Youssef', 'Hamdan', 'Issa', 'Kassem', 'Sabbagh', 'Rahal');
    v_cust    t_customers;
    v_late    t_late;
    c         t_customer;
    v_exists  NUMBER;
    v_age     NUMBER;
    v_type    VARCHAR2(30);
    v_credit  BOOLEAN;
    v_card    VARCHAR2(30);
    v_cvv     VARCHAR2(4);
    v_birth   DATE;
    v_opened  DATE;
    v_rate    NUMBER;
    v_term    NUMBER;
    v_score   NUMBER;
    v_applied DATE;
    v_month   DATE;
    v_balance NUMBER;
    v_other   PLS_INTEGER;
    v_tx_id   NUMBER := c_base;
    v_pay_id  NUMBER := c_base;

    -- Random whole number between two values, both included
    FUNCTION rnd(p_low NUMBER, p_high NUMBER) RETURN NUMBER IS
    BEGIN
        RETURN TRUNC(DBMS_RANDOM.VALUE(p_low, p_high + 1));
    END;

    -- TRUE in p_percent of the calls
    FUNCTION chance(p_percent NUMBER) RETURN BOOLEAN IS
    BEGIN
        RETURN DBMS_RANDOM.VALUE(0, 100) < p_percent;
    END;

    -- An employee of the account's branch, sometimes of another branch
    FUNCTION employee_for(p_branch NUMBER) RETURN NUMBER IS
        v_branch NUMBER := p_branch;
    BEGIN
        IF chance(15) THEN
            v_branch := rnd(1, 4);
        END IF;
        RETURN c_base + (v_branch - 1) * 2 + rnd(1, 2);
    END;

    -- Activity of a branch changes from quarter to quarter
    FUNCTION activity(p_branch NUMBER, p_date DATE) RETURN NUMBER IS
        q NUMBER := TO_NUMBER(TO_CHAR(p_date, 'Q'));
    BEGIN
        RETURN CASE p_branch
                   WHEN 1 THEN 0.80 + 0.20 * q      -- grows
                   WHEN 2 THEN 1.70 - 0.20 * q      -- declines
                   WHEN 3 THEN CASE q WHEN 1 THEN 1 WHEN 2 THEN 0.8 WHEN 3 THEN 0.9 ELSE 1.2 END
                   ELSE        CASE q WHEN 3 THEN 1.6 ELSE 0.9 END   -- summer peak
               END;
    END;

    PROCEDURE add_transaction(p_date DATE, p_type VARCHAR2, p_amount NUMBER, p_text VARCHAR2,
                              p_sender NUMBER, p_receiver NUMBER, p_external NUMBER,
                              p_card NUMBER, p_employee NUMBER) IS
    BEGIN
        v_tx_id := v_tx_id + 1;
        INSERT INTO Bank_Transaction (Transaction_ID, Transaction_Date, Transaction_Type, Amount, Description,
                                      Sender_Account_ID, Receiver_Account_ID, ECustomer_ID, Card_ID, Employee_ID)
        VALUES (v_tx_id, p_date, p_type, p_amount, p_text,
                p_sender, p_receiver, p_external, p_card, p_employee);
    END;

    PROCEDURE add_payment(p_cust t_customer, p_date DATE, p_status VARCHAR2, p_fee NUMBER, p_cut_off DATE) IS
    BEGIN
        v_pay_id := v_pay_id + 1;
        -- Remaining_Balance is calculated by the loan payment trigger
        INSERT INTO Loan_Payment (Payment_ID, Loan_ID, Customer_ID, Account_ID, Payment_Date, Payment_Amount,
                                  Remaining_Balance, Payment_Status, Late_Fee, Account_Cut_Off_Date)
        VALUES (v_pay_id, p_cust.loan_id, p_cust.customer_id, p_cust.account_id, p_date, p_cust.monthly,
                0, p_status, p_fee, p_cut_off);
    END;
BEGIN
    SELECT COUNT(*) INTO v_exists FROM Customer WHERE Customer_ID > c_base;
    IF v_exists > 0 THEN
        RAISE_APPLICATION_ERROR(-20100, 'The test data is already loaded. Nothing was added.');
    END IF;

    DBMS_RANDOM.SEED(2026);   -- same data on every computer

    -- 1. Two more employees per branch
    FOR i IN 1 .. 8 LOOP
        INSERT INTO Employee (Employee_ID, First_Name, Last_Name, Position, Branch_ID)
        VALUES (c_base + i, v_first(i), v_last(i), 'Teller', CEIL(i / 2));
    END LOOP;

    -- 2. Customers, each with an account, and possibly a card and a loan
    FOR i IN 1 .. c_customers LOOP
        c := NULL;
        c.customer_id := c_base + i;
        c.account_id  := c_base + i;
        c.branch_id   := CASE WHEN i <= 60 THEN 1 WHEN i <= 110 THEN 2 WHEN i <= 160 THEN 3 ELSE 4 END;
        v_age         := rnd(19, 70);
        v_birth       := ADD_MONTHS(DATE '2026-01-01', -12 * v_age) - rnd(0, 360);
        v_opened      := DATE '2024-01-01' + rnd(0, 700);
        v_type        := CASE rnd(1, 3) WHEN 1 THEN 'SAVINGS' WHEN 2 THEN 'CHECKING' ELSE 'BUSINESS' END;
        c.income      := CASE rnd(1, 3) WHEN 1 THEN rnd(60, 119) WHEN 2 THEN rnd(120, 299) ELSE rnd(300, 700) END * 10;

        INSERT INTO Customer (Customer_ID, First_Name, Last_Name, Date_of_Birth, Address, Phone, Email)
        VALUES (c.customer_id, v_first(MOD(i - 1, 16) + 1), v_last(MOD(i - 1, 13) + 1),
                v_birth,
                CASE c.branch_id WHEN 3 THEN 'Aleppo' WHEN 4 THEN 'Latakia' ELSE 'Damascus' END,
                '+963-900-' || (100000 + i), 'customer' || c.customer_id || '@example.com');

        INSERT INTO Account (Account_ID, Account_Number, Account_Type, Balance, Opening_Date, Branch_ID)
        VALUES (c.account_id, 'ACC-TEST-' || c.account_id, v_type, c.income * 2,
                v_opened, c.branch_id);

        INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share)
        VALUES (c.customer_id, c.account_id, CASE WHEN MOD(i, 10) = 9 THEN 60 ELSE 100 END);
        IF MOD(i, 10) = 0 THEN   -- shares the previous customer's account
            INSERT INTO Customer_Account (Customer_ID, Account_ID, Ownership_Share)
            VALUES (c.customer_id, c.account_id - 1, 40);
        END IF;

        v_credit := FALSE;
        IF chance(75) THEN
            v_credit  := chance(50);
            v_card    := CASE WHEN v_credit THEN 'CREDIT' ELSE 'DEBIT' END;
            v_cvv     := LPAD(rnd(0, 999), 3, '0');
            c.card_id := c_base + i;
            INSERT INTO Card (Card_ID, Card_Number, Card_Type, Expiration_Date, CVV_Code, Issue_Date,
                              Card_Status, Account_ID, Customer_ID)
            VALUES (c.card_id, '4000' || LPAD(c.card_id, 12, '0'), v_card,
                    DATE '2028-12-31', v_cvv, DATE '2025-12-31',
                    'ACTIVE', c.account_id, c.customer_id);
        END IF;

        IF chance(85) THEN
            v_term    := 12 * rnd(1, 3);
            c.monthly := ROUND(c.income * rnd(15, 30) / 100, -1);
            v_applied := ADD_MONTHS(DATE '2025-12-01', rnd(0, 6)) + rnd(0, 24);
            v_rate    := rnd(12, 20) / 2;
            c.loan_id := c_base + i;
            INSERT INTO Loan (Loan_ID, Loan_Amount, Interest_Rate, Term, Application_Date, Approval_Status, Customer_ID)
            VALUES (c.loan_id, c.monthly * v_term, v_rate, v_term, v_applied,
                    CASE WHEN MOD(i, 20) = 7 THEN 'REJECTED' WHEN MOD(i, 20) = 13 THEN 'PENDING' ELSE 'APPROVED' END,
                    c.customer_id);
            IF MOD(i, 20) IN (7, 13) THEN
                c.loan_id := NULL;   -- not approved, so no payments
            ELSE
                c.first_due := ADD_MONTHS(TRUNC(v_applied, 'MM'), 1);
            END IF;

            -- Chance of paying late, built in so that Weka has a pattern to find (3.8)
            v_score := 5
                     + CASE WHEN c.income < 1200 THEN 40 WHEN c.income < 3000 THEN 12 ELSE 0 END
                     + CASE WHEN v_age <= 25 THEN 30 WHEN v_age <= 35 THEN 10 ELSE 0 END
                     + CASE WHEN v_type = 'CHECKING' THEN 8 ELSE 0 END
                     + CASE WHEN v_credit THEN 0 ELSE 7 END;
            c.risky := chance(v_score);
        END IF;
        v_cust(i) := c;
    END LOOP;

    -- 3. Movements, month by month and in date order
    FOR m IN 0 .. 11 LOOP
        v_month := ADD_MONTHS(DATE '2026-01-01', m);

        -- Days 1-5: monthly income
        FOR i IN 1 .. c_customers LOOP
            c := v_cust(i);
            add_transaction(v_month + rnd(0, 4), 'DEPOSIT',
                            ROUND(c.income * activity(c.branch_id, v_month) * rnd(95, 105) / 100, 2),
                            'Monthly income', c.account_id, NULL, NULL, NULL,
                            CASE WHEN chance(70) THEN employee_for(c.branch_id) END);
        END LOOP;

        -- Days 8-14: loan payments on time (the due date is day 15)
        FOR i IN 1 .. c_customers LOOP
            c := v_cust(i);
            v_late(i) := FALSE;
            IF c.loan_id IS NOT NULL AND c.first_due <= v_month THEN
                v_late(i) := chance(CASE WHEN c.risky THEN 50 ELSE 4 END);
                IF NOT v_late(i) THEN
                    add_payment(c, v_month + rnd(7, 13), 'COMPLETED', 0, v_month + 14);
                END IF;
            END IF;
        END LOOP;

        -- Days 15-18: withdrawals, by card at an ATM or at a branch
        FOR i IN 1 .. c_customers LOOP
            c := v_cust(i);
            IF chance(80) THEN
                add_transaction(v_month + rnd(14, 17), 'WITHDRAWAL',
                                ROUND(c.income * activity(c.branch_id, v_month) * rnd(15, 35) / 100, -1),
                                CASE WHEN c.card_id IS NULL THEN 'Branch withdrawal' ELSE 'ATM withdrawal' END,
                                c.account_id, NULL, NULL, c.card_id,
                                CASE WHEN c.card_id IS NULL THEN employee_for(c.branch_id) END);
            END IF;
        END LOOP;

        -- Days 19-23: late loan payments with a 5% fee
        FOR i IN 1 .. c_customers LOOP
            IF v_late(i) THEN
                c := v_cust(i);
                add_payment(c, v_month + rnd(18, 22), 'LATE', ROUND(c.monthly * 0.05, 2), v_month + 14);
            END IF;
        END LOOP;

        -- Days 24-27: transfers, inside the bank or to an external customer
        FOR i IN 1 .. c_customers LOOP
            c := v_cust(i);
            IF chance(45) THEN
                SELECT Balance INTO v_balance FROM Account WHERE Account_ID = c.account_id;
                v_balance := LEAST(ROUND(c.income * activity(c.branch_id, v_month) * rnd(10, 30) / 100, -1),
                                   TRUNC(v_balance / 2));
                v_other := MOD(i - 1 + rnd(1, c_customers - 1), c_customers) + 1;   -- never the same customer
                IF v_balance > 0 AND chance(70) THEN
                    add_transaction(v_month + rnd(23, 26), 'TRANSFER', v_balance, 'Internal transfer',
                                    c.account_id, v_cust(v_other).account_id, NULL, NULL,
                                    CASE WHEN chance(50) THEN employee_for(c.branch_id) END);
                ELSIF v_balance > 0 THEN
                    add_transaction(v_month + rnd(23, 26), 'TRANSFER', v_balance, 'External transfer',
                                    c.account_id, NULL, rnd(301, 302), NULL,
                                    CASE WHEN chance(50) THEN employee_for(c.branch_id) END);
                END IF;
            END IF;
        END LOOP;
    END LOOP;
END;
/

COMMIT;

-- Check: movements per branch and quarter of 2026
SELECT b.Branch_Code, TO_CHAR(m.movement_date, 'Q') AS quarter, COUNT(*) AS movements, SUM(m.amount) AS total
FROM (SELECT Sender_Account_ID AS account_id, Transaction_Date AS movement_date, Amount FROM Bank_Transaction
      UNION ALL
      SELECT Account_ID, Payment_Date, Payment_Amount FROM Loan_Payment) m
JOIN Account a ON a.Account_ID = m.account_id
JOIN Branch  b ON b.Branch_ID  = a.Branch_ID
WHERE EXTRACT(YEAR FROM m.movement_date) = 2026
GROUP BY b.Branch_Code, TO_CHAR(m.movement_date, 'Q')
ORDER BY b.Branch_Code, quarter;
