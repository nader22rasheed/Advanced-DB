-- =========================================================================
-- Part 2 - Setup: Extra privileges needed to create PL/SQL objects
-- Run as SYSTEM (orcl_system)
-- Task 1.5 allowed homeworku to connect and create tables only. Triggers,
-- functions and sequences each need their own system privilege.
-- =========================================================================
GRANT CREATE TRIGGER, CREATE PROCEDURE, CREATE SEQUENCE TO homeworku;

SELECT privilege
FROM dba_sys_privs
WHERE grantee = 'HOMEWORKU'
ORDER BY privilege;
