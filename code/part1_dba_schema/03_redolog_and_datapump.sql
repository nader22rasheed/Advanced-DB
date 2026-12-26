-- =========================================================================
-- Part 1 - Task 1.7: Force Redo Log Switch and Display Redo Log Status
-- Run as SYSTEM (orcl_system)
-- =========================================================================

-- 1) Check current Redo Log groups and status BEFORE switching
SELECT
    l.group#,
    l.sequence#,
    ROUND(l.bytes / 1024 / 1024, 2) AS size_mb,
    l.status,
    l.archived,
    lf.member AS file_path
FROM v$log l
JOIN v$logfile lf ON l.group# = lf.group#
ORDER BY l.group#;

-- 2) Force Oracle to switch from the current Redo Log group to the next
ALTER SYSTEM SWITCH LOGFILE;

-- 3) Check Redo Log groups and status AFTER switching
SELECT
    l.group#,
    l.sequence#,
    ROUND(l.bytes / 1024 / 1024, 2) AS size_mb,
    l.status,
    l.archived,
    lf.member AS file_path
FROM v$log l
JOIN v$logfile lf ON l.group# = lf.group#
ORDER BY l.group#;

-- =========================================================================
-- Part 1 - Task 1.8: Metadata-Only Logical Backup using Oracle Data Pump
-- =========================================================================

-- Step 1 (Windows CMD): Create the physical backup folder on the OS
-- mkdir C:\homework_backup

-- Step 2 (SQL Developer - Run as SYSTEM / orcl_system):
-- Create logical directory object mapped to the physical folder
CREATE OR REPLACE DIRECTORY homework_dp_dir AS 'C:\homework_backup';

-- Verify the directory object in the data dictionary
SELECT directory_name, directory_path
FROM dba_directories
WHERE directory_name = 'HOMEWORK_DP_DIR';

-- Step 3 (Windows CMD - Run from Oracle 11gR2 Enterprise BIN):
-- Export full schema structure of HOMEWORKU without table row data
-- Replace <SYSTEM_PASSWORD> with the actual SYSTEM password before running:
-- "C:\app\Sysuser\product\11.2.0\dbhome_1\BIN\expdp.exe" system/<SYSTEM_PASSWORD>@localhost:1522/orcl SCHEMAS=homeworku CONTENT=METADATA_ONLY DIRECTORY=homework_dp_dir DUMPFILE=homeworku_meta.dmp LOGFILE=homeworku_meta.log REUSE_DUMPFILES=YES

-- Output log attached at: report/logs/homeworku_meta.log
