-- =========================================================================
-- Part 2 - Task 2.3: Check the balance before a withdrawal or transfer, and
-- update the sender/receiver balances for every new transaction
-- Run as HOMEWORKU (orcl_homeworku)
--
-- Sender_Account_ID is the account the operation is performed on:
--   DEPOSIT    -> sender balance increases
--   WITHDRAWAL -> sender balance decreases
--   TRANSFER   -> sender decreases, internal receiver increases
--                 (external customer: only the sender changes)
-- =========================================================================
CREATE OR REPLACE TRIGGER trg_tx_balance
BEFORE INSERT ON Bank_Transaction
FOR EACH ROW
DECLARE
    v_balance Account.Balance%TYPE;
BEGIN
    IF :NEW.Transaction_Type = 'TRANSFER' THEN
        IF :NEW.Receiver_Account_ID IS NULL AND :NEW.ECustomer_ID IS NULL THEN
            RAISE_APPLICATION_ERROR(-20006, 'A transfer needs a receiver account or an external customer.');
        END IF;
    ELSIF :NEW.Receiver_Account_ID IS NOT NULL OR :NEW.ECustomer_ID IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20007, 'Only a transfer can have a receiver.');
    END IF;

    -- Lock both accounts, always in the same order, so two sessions cannot
    -- spend the same balance or deadlock each other
    FOR acc IN (SELECT Account_ID, Balance
                FROM Account
                WHERE Account_ID IN (:NEW.Sender_Account_ID, :NEW.Receiver_Account_ID)
                ORDER BY Account_ID
                FOR UPDATE)
    LOOP
        IF acc.Account_ID = :NEW.Sender_Account_ID THEN
            v_balance := acc.Balance;
        END IF;
    END LOOP;

    IF :NEW.Transaction_Type = 'DEPOSIT' THEN
        UPDATE Account
        SET Balance = Balance + :NEW.Amount
        WHERE Account_ID = :NEW.Sender_Account_ID;
    ELSE
        IF v_balance < :NEW.Amount THEN
            RAISE_APPLICATION_ERROR(-20008,
                'Insufficient balance in account ' || :NEW.Sender_Account_ID
                || ': available ' || v_balance || ', requested ' || :NEW.Amount || '.');
        END IF;

        UPDATE Account
        SET Balance = Balance - :NEW.Amount
        WHERE Account_ID = :NEW.Sender_Account_ID;

        IF :NEW.Receiver_Account_ID IS NOT NULL THEN
            UPDATE Account
            SET Balance = Balance + :NEW.Amount
            WHERE Account_ID = :NEW.Receiver_Account_ID;
        END IF;
    END IF;
END;
/
SHOW ERRORS
