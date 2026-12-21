-- =========================================================================
-- Part 1 - Task 1.1: Create Tablespace homeworkts
-- 1000 MB total across 3 datafiles (334M + 333M + 333M)
-- AUTOEXTEND ON NEXT 10M up to 2000 MB total (667M + 667M + 666M)
-- =========================================================================
CREATE TABLESPACE homeworkts
  DATAFILE
    'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS01.DBF' SIZE 334M AUTOEXTEND ON NEXT 10M MAXSIZE 667M,
    'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS02.DBF' SIZE 333M AUTOEXTEND ON NEXT 10M MAXSIZE 667M,
    'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS03.DBF' SIZE 333M AUTOEXTEND ON NEXT 10M MAXSIZE 666M
  EXTENT MANAGEMENT LOCAL
  SEGMENT SPACE MANAGEMENT AUTO;

-- =========================================================================
-- Part 1 - Task 1.2: Methods to Expand a Full Tablespace (Reference Only)
-- =========================================================================
-- Method 1: Add a new datafile
-- ALTER TABLESPACE homeworkts
--   ADD DATAFILE 'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS04.DBF'
--   SIZE 500M AUTOEXTEND ON NEXT 10M MAXSIZE 1000M;

-- Method 2: Resize an existing datafile
-- ALTER DATABASE DATAFILE 'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS01.DBF'
--   RESIZE 1000M;

-- Method 3: Increase MAXSIZE for auto-extension
-- ALTER DATABASE DATAFILE 'C:\APP\SYSUSER\ORADATA\ORCL\HOMEWORKTS01.DBF'
--   AUTOEXTEND ON NEXT 10M MAXSIZE 2000M;

-- =========================================================================
-- Part 1 - Task 1.3: Query All Tablespaces, Total Size (MB), and File Paths
-- =========================================================================
SELECT
    tablespace_name,
    ROUND(SUM(bytes) OVER (PARTITION BY tablespace_name) / 1024 / 1024, 2) AS total_ts_mb,
    ROUND(bytes / 1024 / 1024, 2) AS file_size_mb,
    file_name
FROM (
    SELECT tablespace_name, bytes, file_name FROM dba_data_files
    UNION ALL
    SELECT tablespace_name, bytes, file_name FROM dba_temp_files
)
ORDER BY tablespace_name, file_name;