# Advanced Database Project - Bank Management System

- **University:** Damascus University - Faculty of Information Technology Engineering (Software Engineering & Information Systems)
- **Team Members:** Nader, Majd, Ali, Lisa, Lana
- **Environment:** Oracle Database 11g Enterprise Edition (Release `11.2.0.1.0`), Instance `orcl`, Port `1522`, Partitioning enabled.

## Repository Structure
- `docs/`: Versioned assignment documents (`assignment-v1.pdf`).
- `code/part1_dba_schema/`: Oracle DBA setup scripts, Bank OLTP DDL, and seed data.
- `code/part2_plsql/`: PL/SQL triggers, functions, and JSON audit log.
- `code/part3_dw_mining/`: Star Schema DDL, partitioning, materialized views, analytic SQL, and Weka `.arff`.
- `report/`: Diagrams, verification screenshots, and final Arabic report sources.
- `requirements-checklist.md`: Live progress tracker against all assignment requirements.

## Running Part 2
Requires the Part 1 schema and seed data. Load the seed data first: once the triggers exist, the seed rows would change the balances and one loan payment would be rejected. Run the scripts in `code/part2_plsql/` in this order:
1. `00_privileges.sql` as `SYSTEM`.
2. `01_protect_transactions.sql` to `05_audit_log.sql` as `HOMEWORKU`.
3. `08_demo.sql` as `HOMEWORKU` for one example per task (includes the task 2.6 query), or `07_tests.sql` for the full set of checks. Both insert their own rows, so they work with any stored data, and end with `ROLLBACK`.

When adding more data after Part 2 is installed:
- Every new row in `Bank_Transaction` updates the account balances, and a withdrawal or transfer above the balance is rejected.
- Rows in `Bank_Transaction` cannot be updated or deleted.
- Loan payments must be inserted one row at a time (`INSERT ... VALUES`).

Part 3 needs one more privilege for the materialized view, granted as `SYSTEM`: `GRANT CREATE MATERIALIZED VIEW TO homeworku;`
