-- =========================================================================
-- Part 2 - Task 2.5: Audit log for all tables and all operations, storing
-- the old row values as JSON. Applied to the Account table as the example.
-- Run as HOMEWORKU (orcl_homeworku)
--
-- Oracle 11g has no JSON functions (they start in 12c), so the JSON text is
-- built in PL/SQL and stored in a CLOB.
-- =========================================================================

-- One table serves every audited table: Table_Name + Record_ID identify the row
CREATE TABLE Audit_Log (
    Log_ID          NUMBER(12)    NOT NULL,
    Table_Name      VARCHAR2(30)  NOT NULL,
    Record_ID       VARCHAR2(100) NOT NULL,
    Operation_Type  VARCHAR2(6)   NOT NULL,
    Old_Values      CLOB,
    Operation_Date  TIMESTAMP     DEFAULT SYSTIMESTAMP NOT NULL,
    Executed_By     VARCHAR2(30)  NOT NULL,
    CONSTRAINT pk_audit_log  PRIMARY KEY (Log_ID),
    CONSTRAINT chk_audit_op  CHECK (Operation_Type IN ('INSERT', 'UPDATE', 'DELETE')),
    -- INSERT is the only operation without old values
    CONSTRAINT chk_audit_old CHECK (Operation_Type = 'INSERT' OR Old_Values IS NOT NULL)
);

CREATE SEQUENCE seq_audit_log;

-- Returns a text value as a JSON string: quoted, with special characters escaped
CREATE OR REPLACE FUNCTION fn_json_string (p_value IN VARCHAR2)
RETURN VARCHAR2
IS
    v_text VARCHAR2(32767) := p_value;
BEGIN
    IF v_text IS NULL THEN
        RETURN 'null';
    END IF;

    v_text := REPLACE(v_text, '\', '\\');
    v_text := REPLACE(v_text, '"', '\"');
    v_text := REPLACE(v_text, CHR(13), '\r');
    v_text := REPLACE(v_text, CHR(10), '\n');
    v_text := REPLACE(v_text, CHR(9), '\t');

    RETURN '"' || v_text || '"';
END;
/
SHOW ERRORS

CREATE OR REPLACE TRIGGER trg_audit_account
AFTER INSERT OR UPDATE OR DELETE ON Account
FOR EACH ROW
DECLARE
    v_operation  Audit_Log.Operation_Type%TYPE;
    v_old_values VARCHAR2(4000);
BEGIN
    IF INSERTING THEN
        v_operation := 'INSERT';
    ELSIF UPDATING THEN
        v_operation := 'UPDATE';
    ELSE
        v_operation := 'DELETE';
    END IF;

    IF NOT INSERTING THEN
        v_old_values :=
            '{"Account_ID":'      || :OLD.Account_ID
            || ',"Account_Number":' || fn_json_string(:OLD.Account_Number)
            || ',"Account_Type":'   || fn_json_string(:OLD.Account_Type)
            || ',"Balance":'        || TO_CHAR(:OLD.Balance, 'FM9999999999990.00')
            || ',"Opening_Date":'   || fn_json_string(TO_CHAR(:OLD.Opening_Date, 'YYYY-MM-DD'))
            || ',"Branch_ID":'      || :OLD.Branch_ID
            || '}';
    END IF;

    INSERT INTO Audit_Log (Log_ID, Table_Name, Record_ID, Operation_Type, Old_Values, Executed_By)
    VALUES (seq_audit_log.NEXTVAL, 'ACCOUNT', NVL(:OLD.Account_ID, :NEW.Account_ID),
            v_operation, v_old_values, USER);
END;
/
SHOW ERRORS
