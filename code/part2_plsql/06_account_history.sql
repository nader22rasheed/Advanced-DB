-- =========================================================================
-- Part 2 - Task 2.6: All changes made to account 1001, newest first
-- Run as HOMEWORKU (orcl_homeworku)
-- =========================================================================
SET LINESIZE 200
SET PAGESIZE 100
SET LONG 4000
SET LONGCHUNKSIZE 4000
COLUMN log_id          FORMAT 99999
COLUMN operation_type  FORMAT A14
COLUMN executed_by     FORMAT A11
COLUMN old_values      FORMAT A70

SELECT
    Log_ID,
    Operation_Type,
    TO_CHAR(Operation_Date, 'YYYY-MM-DD HH24:MI:SS') AS operation_time,
    Executed_By,
    Old_Values
FROM Audit_Log
WHERE Table_Name = 'ACCOUNT'
  AND Record_ID  = '1001'
ORDER BY Operation_Date DESC, Log_ID DESC;
