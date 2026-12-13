-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V function 3 of 3: total spend of one customer, for a lookup.
-- Called from the application when it shows a customer's account page.
-- Raises -20004 if the customer does not exist, so a typo is not shown as zero spend.
-- Cancelled lines (negative quantity) reduce the total, as they should.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE FUNCTION fn_customer_spend (
  p_customer_id IN VARCHAR2
) RETURN NUMBER
IS
  v_exists NUMBER;
  v_total  NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_exists
  FROM customer
  WHERE customer_id = p_customer_id;

  IF v_exists = 0 THEN
    RAISE_APPLICATION_ERROR(-20004, 'Customer does not exist: ' || p_customer_id);
  END IF;

  SELECT NVL(SUM(l.quantity * l.unit_price), 0) INTO v_total
  FROM invoice i
  JOIN invoice_line l ON l.invoice_no = i.invoice_no
  WHERE i.customer_id = p_customer_id;

  RETURN ROUND(v_total, 2);
END fn_customer_spend;
/
SHOW ERRORS FUNCTION fn_customer_spend
