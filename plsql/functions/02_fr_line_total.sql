-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V function 2 of 3: the money value of one invoice line.
-- Used wherever a line total is needed, so the rounding rule is written once.
-- Deterministic: the same inputs always give the same result.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE FUNCTION fn_line_total (
  p_quantity   IN NUMBER,
  p_unit_price IN NUMBER
) RETURN NUMBER
DETERMINISTIC
IS
BEGIN
  RETURN ROUND(p_quantity * p_unit_price, 2);
END fn_line_total;
/
SHOW ERRORS FUNCTION fn_line_total
