-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Audit log queries for AUDIT_LOG (Phase VI Task 4).
-- Columns used: audit_id, db_user, attempt_time, table_name, operation, result, message.
-- Run with the sysdba connection (F5), or as emmanuel_admin.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Q1. The 20 most recent attempts, allowed or denied.
SELECT audit_id, db_user,
       TO_CHAR(attempt_time, 'DD-MON-YY HH24:MI:SS') AS attempt_time,
       table_name, operation, result, message
FROM audit_log
ORDER BY audit_id DESC
FETCH FIRST 20 ROWS ONLY;

-- Q2. Every denied attempt, newest first.
SELECT audit_id, db_user,
       TO_CHAR(attempt_time, 'DD-MON-YY HH24:MI:SS') AS attempt_time,
       table_name, operation, message
FROM audit_log
WHERE result = 'DENIED'
ORDER BY audit_id DESC;

-- Q3. Denied INSERT attempts per user per day.
SELECT db_user,
       TRUNC(attempt_time) AS attempt_day,
       COUNT(*) AS denied_inserts
FROM audit_log
WHERE result = 'DENIED'
  AND operation = 'INSERT'
GROUP BY db_user, TRUNC(attempt_time)
ORDER BY attempt_day DESC, db_user;

-- Q4. Allowed and denied counts per table and operation.
SELECT table_name, operation,
       SUM(CASE WHEN result = 'ALLOWED' THEN 1 ELSE 0 END) AS allowed,
       SUM(CASE WHEN result = 'DENIED'  THEN 1 ELSE 0 END) AS denied
FROM audit_log
GROUP BY table_name, operation
ORDER BY table_name, operation;

-- Q5. Denied attempts by reason (the day type that blocked them).
SELECT message, COUNT(*) AS attempts
FROM audit_log
WHERE result = 'DENIED'
GROUP BY message
ORDER BY attempts DESC;

-- Q6. Total rows in the audit log, by result.
SELECT result, COUNT(*) AS total_rows
FROM audit_log
GROUP BY result
ORDER BY result;
