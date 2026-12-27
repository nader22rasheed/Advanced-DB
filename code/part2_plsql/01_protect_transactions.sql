-- =========================================================================
-- Part 2 - Task 2.1: Prevent UPDATE/DELETE on financial transactions
-- Run as HOMEWORKU (orcl_homeworku)
-- A wrong transaction is corrected by inserting a reverse transaction.
-- =========================================================================
CREATE OR REPLACE TRIGGER trg_tx_immutable
BEFORE UPDATE OR DELETE ON Bank_Transaction
BEGIN
    IF UPDATING THEN
        RAISE_APPLICATION_ERROR(-20001, 'Financial transactions cannot be updated.');
    ELSE
        RAISE_APPLICATION_ERROR(-20002, 'Financial transactions cannot be deleted.');
    END IF;
END;
/
SHOW ERRORS
