# Requirements Checklist - Advanced Database Project

## Changelog
- **v1**: Initial assignment requirements (`docs/assignment-v1.pdf`).

## Part 1: Oracle Administration & Bank Schema
- [x] 1.1 Create tablespace `homeworkts` (1000 MB, 3 datafiles, AUTOEXTEND 10 MB, MAXSIZE 2000 MB)
- [x] 1.2 Explain methods to expand a full tablespace
- [x] 1.3 Query all tablespaces, total sizes, and physical paths (output saved)
- [x] 1.4 Create profile `homeworkpf` (30d password, 3 failed attempts -> 1d lock, 15m idle, max 2 sessions)
- [x] 1.5 Create user `homeworku` (default `homeworkts`, 100 MB quota, connect + create table)
- [x] 1.6 Create role (connect, create index, SELECT/DML on another schema's table), assign to `homeworku`, test
- [ ] 1.7 Force Redo Log switch and query log status (output saved)
- [ ] 1.8 Metadata-only Data Pump export for `homeworku` + attach log file
- [ ] 1.9 Build 10-table Bank Management System schema + seed data

## Part 2: Active Databases & PL/SQL
- [ ] 2.1 Prevent UPDATE/DELETE on financial transactions
- [ ] 2.2 Prevent DELETE on accounts with unpaid loans or positive balance
- [ ] 2.3 Validate balance and update sender/receiver balances on transactions
- [ ] 2.4 Auto-calculate remaining loan balance and deduct payment from account
- [ ] 2.5 Build universal JSON audit log table + trigger on `Account`
- [ ] 2.6 Query all changes for Account 1001 in descending order (output saved)

## Part 3: Multidimensional Databases & Data Mining
- [ ] 3.1 Choose and justify multidimensional schema
- [ ] 3.2 Draw Fact/Dimension diagram with measures and hierarchies
- [ ] 3.3 Explain surrogate keys and operational table denormalization
- [ ] 3.4 DDL for Fact, Time, and Account + Fact partitioning + composite partitioning explanation
- [ ] 3.5 Fast-refresh Materialized View (Fact + Time + Branch)
- [ ] 3.6 2026 ROLLUP query by Region, City, and Quarter with subtotals and grand total
- [ ] 3.7 2026 Analytic SQL (branch total, regional rank, YTD cumulative sum, QoQ growth)
- [ ] 3.8 Export Weka `.arff` sample and predict `Loan_Default`

## Submission
- [ ] Organized Arabic technical report (PDF) with all code, outputs, logs, and diagrams
- [ ] Working live demo on team laptop