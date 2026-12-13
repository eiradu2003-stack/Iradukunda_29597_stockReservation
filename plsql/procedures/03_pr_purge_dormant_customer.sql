-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V procedure 2 of 4: cancel an invoice that has not been fulfilled.
-- Changes data: DELETE from INVOICE. Its lines go automatically through
-- ON DELETE CASCADE (fk_invoice_line_invoice), so the whole sale is removed as one unit.
-- Parameters: p_invoice_no IN; p_lines_removed IN OUT, so a caller can total the
-- lines removed across several cancellations (pass 0 to start).
-- Transaction: SAVEPOINT on entry, ROLLBACK TO on error. Does not commit.
-- Error codes: -20006 invoice not found.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE PROCEDURE pr_cancel_invoice (
  p_invoice_no    IN     VARCHAR2,
  p_lines_removed IN OUT NUMBER
)
IS
  v_exists NUMBER;
  v_lines  NUMBER;
BEGIN
  SAVEPOINT sp_cancel_invoice;

  SELECT COUNT(*) INTO v_exists
  FROM invoice
  WHERE invoice_no = p_invoice_no;

  IF v_exists = 0 THEN
    RAISE_APPLICATION_ERROR(-20006, 'Invoice not found: ' || p_invoice_no);
  END IF;

  SELECT COUNT(*) INTO v_lines
  FROM invoice_line
  WHERE invoice_no = p_invoice_no;

  DELETE FROM invoice
  WHERE invoice_no = p_invoice_no;   -- lines follow by ON DELETE CASCADE

  p_lines_removed := NVL(p_lines_removed, 0) + v_lines;

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_cancel_invoice;
    RAISE;
END pr_cancel_invoice;
/
SHOW ERRORS PROCEDURE pr_cancel_invoice
