-- =========================================================================
-- Part 2 - Task 2.2: Prevent DELETE on an account that has a positive
-- balance or whose owner still has unpaid loans
-- Run as HOMEWORKU (orcl_homeworku)
-- =========================================================================

-- Total amount a customer still owes on approved loans
CREATE OR REPLACE FUNCTION fn_customer_debt (p_customer_id IN NUMBER)
RETURN NUMBER
IS
    v_debt NUMBER;
BEGIN
    SELECT NVL(SUM(l.Loan_Amount - NVL(p.paid, 0)), 0)
    INTO v_debt
    FROM Loan l
    LEFT JOIN (SELECT Loan_ID, SUM(Payment_Amount) AS paid
               FROM Loan_Payment
               GROUP BY Loan_ID) p ON p.Loan_ID = l.Loan_ID
    WHERE l.Customer_ID = p_customer_id
      AND l.Approval_Status = 'APPROVED';

    RETURN v_debt;
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_account_delete
BEFORE DELETE ON Account
FOR EACH ROW
DECLARE
    v_owners_in_debt NUMBER;
BEGIN
    IF :OLD.Balance > 0 THEN
        RAISE_APPLICATION_ERROR(-20003,
            'Account ' || :OLD.Account_ID || ' cannot be deleted: balance is ' || :OLD.Balance || '.');
    END IF;

    SELECT COUNT(*)
    INTO v_owners_in_debt
    FROM Customer_Account ca
    WHERE ca.Account_ID = :OLD.Account_ID
      AND fn_customer_debt(ca.Customer_ID) > 0;

    IF v_owners_in_debt > 0 THEN
        RAISE_APPLICATION_ERROR(-20004,
            'Account ' || :OLD.Account_ID || ' cannot be deleted: its owner has unpaid loans.');
    END IF;
END;
/
SHOW ERRORS

-- The foreign key forces the ownership rows to be deleted before the account.
-- Without this trigger, removing them first would hide the owner's loans from
-- trg_account_delete.
CREATE OR REPLACE TRIGGER trg_owner_delete
BEFORE DELETE ON Customer_Account
FOR EACH ROW
BEGIN
    IF fn_customer_debt(:OLD.Customer_ID) > 0 THEN
        RAISE_APPLICATION_ERROR(-20005,
            'Customer ' || :OLD.Customer_ID || ' cannot be unlinked from account '
            || :OLD.Account_ID || ': unpaid loans exist.');
    END IF;
END;
/
SHOW ERRORS
