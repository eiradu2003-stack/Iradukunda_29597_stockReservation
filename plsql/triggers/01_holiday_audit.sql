-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase VI Task 1: the HOLIDAYS table and the audit log table.
-- HOLIDAYS holds the public holiday dates that the rule blocks.
-- AUDIT_LOG records every attempt, allowed or denied: the user, date and time,
-- the table, the operation and the result.
-- Run with the sysdba connection (F5).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Holiday dates. Enter the official public holiday dates for each month, from the
-- official source, before the rule is tested. No dates are invented here.
CREATE TABLE holidays (
  holiday_date  DATE           CONSTRAINT pk_holidays PRIMARY KEY,
  holiday_name  VARCHAR2(100)  CONSTRAINT nn_holidays_name NOT NULL
) TABLESPACE stock_data;

-- Audit log: one row per attempt. attempt_time has a DEFAULT, so it is filled
-- automatically and cannot be forgotten.
CREATE TABLE audit_log (
  audit_id       NUMBER GENERATED ALWAYS AS IDENTITY
                 CONSTRAINT pk_audit_log PRIMARY KEY,
  db_user        VARCHAR2(30)   CONSTRAINT nn_audit_db_user NOT NULL,
  attempt_time   TIMESTAMP      DEFAULT SYSTIMESTAMP CONSTRAINT nn_audit_attempt_time NOT NULL,
  table_name     VARCHAR2(30)   CONSTRAINT nn_audit_table_name NOT NULL,
  operation      VARCHAR2(10)   CONSTRAINT nn_audit_operation NOT NULL
                 CONSTRAINT ck_audit_operation CHECK (operation IN ('INSERT', 'UPDATE', 'DELETE')),
  result         VARCHAR2(10)   CONSTRAINT nn_audit_result NOT NULL
                 CONSTRAINT ck_audit_result CHECK (result IN ('ALLOWED', 'DENIED')),
  message        VARCHAR2(400)
) TABLESPACE stock_data;

-- Show the two new tables.
SELECT table_name, tablespace_name FROM dba_tables
WHERE owner = 'EMMANUEL_ADMIN' AND table_name IN ('HOLIDAYS', 'AUDIT_LOG')
ORDER BY table_name;
