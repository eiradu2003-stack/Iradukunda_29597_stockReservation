-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase VI Task 3 and Task 4: the rule triggers and the audit logging.
-- Rule: INSERT, UPDATE and DELETE are blocked on WEEKDAY and HOLIDAY (see 02_restriction_function.sql).
-- Protected tables: COUNTRY, PRODUCT, CUSTOMER, INVOICE (simple triggers),
--                   INVOICE_LINE (compound trigger, the largest table).
-- Every attempt is logged: DENIED before the error is raised, ALLOWED once the statement passes.
-- The DENIED row survives the rollback because log_attempt uses an autonomous transaction.
-- Run with the sysdba connection (F5).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Writes one audit row and commits it on its own, so it survives a rollback of the statement.
CREATE OR REPLACE PROCEDURE log_attempt (
  p_table   IN VARCHAR2,
  p_op      IN VARCHAR2,
  p_result  IN VARCHAR2,
  p_message IN VARCHAR2
) IS
  PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO audit_log (db_user, table_name, operation, result, message)
  VALUES (SYS_CONTEXT('USERENV', 'SESSION_USER'), p_table, p_op, p_result, p_message);
  COMMIT;
END log_attempt;
/

-- Blocks the statement when the rule applies, with a clear message. Logs the denial first.
CREATE OR REPLACE PROCEDURE check_rule (
  p_table IN VARCHAR2,
  p_op    IN VARCHAR2
) IS
  v_day VARCHAR2(10);
BEGIN
  v_day := day_restriction(SYSDATE);
  IF v_day IN ('WEEKDAY', 'HOLIDAY') THEN
    log_attempt(p_table, p_op, 'DENIED', 'Blocked on ' || v_day);
    RAISE_APPLICATION_ERROR(-20001,
      'Change to ' || p_table || ' is not allowed on ' || v_day ||
      '. Changes are allowed only on weekends that are not public holidays.');
  END IF;
END check_rule;
/

-- Simple triggers: one statement-level trigger per protected table.
-- Each checks the rule once per statement, then logs the allowed attempt.
CREATE OR REPLACE TRIGGER trg_country_rule
BEFORE INSERT OR UPDATE OR DELETE ON country
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  check_rule('COUNTRY', v_op);
  log_attempt('COUNTRY', v_op, 'ALLOWED', 'Allowed on ' || day_restriction(SYSDATE));
END;
/

CREATE OR REPLACE TRIGGER trg_product_rule
BEFORE INSERT OR UPDATE OR DELETE ON product
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  check_rule('PRODUCT', v_op);
  log_attempt('PRODUCT', v_op, 'ALLOWED', 'Allowed on ' || day_restriction(SYSDATE));
END;
/

CREATE OR REPLACE TRIGGER trg_customer_rule
BEFORE INSERT OR UPDATE OR DELETE ON customer
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  check_rule('CUSTOMER', v_op);
  log_attempt('CUSTOMER', v_op, 'ALLOWED', 'Allowed on ' || day_restriction(SYSDATE));
END;
/

CREATE OR REPLACE TRIGGER trg_invoice_rule
BEFORE INSERT OR UPDATE OR DELETE ON invoice
DECLARE
  v_op VARCHAR2(10);
BEGIN
  v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
  check_rule('INVOICE', v_op);
  log_attempt('INVOICE', v_op, 'ALLOWED', 'Allowed on ' || day_restriction(SYSDATE));
END;
/

-- Compound trigger on INVOICE_LINE (one trigger, four timing points).
-- BEFORE STATEMENT checks the rule once per statement, not once per row.
-- AFTER EACH ROW counts the rows changed, without querying the table (no mutating-table error).
-- AFTER STATEMENT logs the allowed attempt once, with the number of rows changed.
CREATE OR REPLACE TRIGGER trg_invoice_line_compound
FOR INSERT OR UPDATE OR DELETE ON invoice_line
COMPOUND TRIGGER
  v_op   VARCHAR2(10);
  v_rows NUMBER := 0;

  BEFORE STATEMENT IS
  BEGIN
    v_op := CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END;
    check_rule('INVOICE_LINE', v_op);
  END BEFORE STATEMENT;

  AFTER EACH ROW IS
  BEGIN
    v_rows := v_rows + 1;
  END AFTER EACH ROW;

  AFTER STATEMENT IS
  BEGIN
    log_attempt('INVOICE_LINE', v_op, 'ALLOWED',
                'Allowed on ' || day_restriction(SYSDATE) || ', rows changed: ' || v_rows);
  END AFTER STATEMENT;
END trg_invoice_line_compound;
/

-- Show the triggers and whether they are enabled.
SELECT trigger_name, table_name, triggering_event, status
FROM user_triggers
WHERE trigger_name LIKE 'TRG_%'
ORDER BY trigger_name;
