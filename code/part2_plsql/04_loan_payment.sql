-- =========================================================================
-- Part 2 - Task 2.4: On a new loan payment, calculate the remaining loan
-- balance automatically and deduct the installment from the customer account
-- Run as HOMEWORKU (orcl_homeworku)
--
-- Any Remaining_Balance value sent in the INSERT is replaced.
-- The trigger reads Loan_Payment itself. Oracle allows that for
-- INSERT ... VALUES, but INSERT ... SELECT is rejected with ORA-04091
-- (mutating table), so payments must be inserted one at a time.
-- =========================================================================
CREATE OR REPLACE TRIGGER trg_loan_payment
BEFORE INSERT ON Loan_Payment
FOR EACH ROW
DECLARE
    v_loan      Loan%ROWTYPE;
    v_paid      NUMBER;
    v_remaining NUMBER;
    v_is_owner  NUMBER;
    v_balance   Account.Balance%TYPE;
BEGIN
    -- Lock the loan so two payments on it are processed one after the other
    SELECT * INTO v_loan
    FROM Loan
    WHERE Loan_ID = :NEW.Loan_ID
    FOR UPDATE;

    IF v_loan.Approval_Status <> 'APPROVED' THEN
        RAISE_APPLICATION_ERROR(-20009,
            'Loan ' || :NEW.Loan_ID || ' does not accept payments: status is ' || v_loan.Approval_Status || '.');
    END IF;

    SELECT COUNT(*) INTO v_is_owner
    FROM Customer_Account
    WHERE Customer_ID = :NEW.Customer_ID
      AND Account_ID  = :NEW.Account_ID;

    IF v_loan.Customer_ID <> :NEW.Customer_ID OR v_is_owner = 0 THEN
        RAISE_APPLICATION_ERROR(-20010, 'The loan and the account must both belong to the paying customer.');
    END IF;

    SELECT NVL(SUM(Payment_Amount), 0) INTO v_paid
    FROM Loan_Payment
    WHERE Loan_ID = :NEW.Loan_ID;

    v_remaining := v_loan.Loan_Amount - v_paid - :NEW.Payment_Amount;

    IF v_remaining < 0 THEN
        RAISE_APPLICATION_ERROR(-20011,
            'Payment exceeds the remaining loan balance of ' || (v_loan.Loan_Amount - v_paid) || '.');
    END IF;

    SELECT Balance INTO v_balance
    FROM Account
    WHERE Account_ID = :NEW.Account_ID
    FOR UPDATE;

    IF v_balance < :NEW.Payment_Amount THEN
        RAISE_APPLICATION_ERROR(-20008,
            'Insufficient balance in account ' || :NEW.Account_ID
            || ': available ' || v_balance || ', requested ' || :NEW.Payment_Amount || '.');
    END IF;

    :NEW.Remaining_Balance := v_remaining;

    UPDATE Account
    SET Balance = Balance - :NEW.Payment_Amount
    WHERE Account_ID = :NEW.Account_ID;

    IF v_remaining = 0 THEN
        UPDATE Loan
        SET Approval_Status = 'PAID'
        WHERE Loan_ID = :NEW.Loan_ID;
    END IF;
END;
/
SHOW ERRORS
