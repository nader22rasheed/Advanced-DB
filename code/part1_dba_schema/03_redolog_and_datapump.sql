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