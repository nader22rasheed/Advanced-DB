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

## Running Part 3
Requires Oracle with partitioning (Part 3 was built and tested on Oracle 21c XE; 11g XE does not support partitioning), the Part 1 seed data and the Part 2 triggers. First run as `SYSTEM`: `GRANT CREATE MATERIALIZED VIEW TO homeworku;`

Then run the scripts in `code/part3_dw_mining/` as `HOMEWORKU`, in this order:
1. `01_dw_schema.sql`: the seven star schema tables, including the partitioned fact table.
2. `02_seed_bank_test_data.sql`: generated test data. Run it once only: the Part 2 trigger does not allow its transactions to be deleted.
3. `03_load_dw.sql`: loads the star schema and checks the totals. Run it once.
4. `04_materialized_view.sql`: step by step, because each step shows one idea.
5. `05_rollup_totals.sql`, `06_branch_performance.sql` and `07_weka_export.sql`: queries only. The last step of each file is the final answer.

`loan_default.arff` is the output of `07_weka_export.sql`. Open it in Weka 3.8 and run `OneR` and `J48` with 10-fold cross-validation. The data is generated, so the result shows the method and is not a finding about real customers.

The editable star schema drawing is `report/star-schema.drawio`, and the report draft is `report/ADB_Report.docx`.
