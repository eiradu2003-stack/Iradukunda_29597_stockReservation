-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V function 1 of 3: validate one invoice line before it is written.
-- Returns 'OK' or a message the user can read. Never raises an error.
-- Limits come from the Phase IV column definitions:
--   quantity   NUMBER(6)    -> at most 999999 in absolute value
--   unit_price NUMBER(10,2) -> at most two decimals, below 100000000

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE FUNCTION fn_validate_line (
  p_quantity   IN NUMBER,
  p_unit_price IN NUMBER
) RETURN VARCHAR2
IS
  c_max_quantity CONSTANT NUMBER := 999999;        -- NUMBER(6)
  c_max_price    CONSTANT NUMBER := 100000000;     -- NUMBER(10,2), exclusive
BEGIN
  IF p_quantity IS NULL OR p_quantity <> TRUNC(p_quantity) THEN
    RETURN 'Quantity must be a whole number.';
  END IF;
  IF p_quantity = 0 THEN
    RETURN 'Quantity cannot be zero.';
  END IF;
  IF ABS(p_quantity) > c_max_quantity THEN
    RETURN 'Quantity is larger than the column allows.';
  END IF;
  IF p_unit_price IS NULL OR p_unit_price < 0 THEN
    RETURN 'Unit price must be zero or more.';
  END IF;
  IF p_unit_price <> ROUND(p_unit_price, 2) THEN
    RETURN 'Unit price can have at most two decimal places.';
  END IF;
  IF p_unit_price >= c_max_price THEN
    RETURN 'Unit price is larger than the column allows.';
  END IF;
  RETURN 'OK';
END fn_validate_line;
/
SHOW ERRORS FUNCTION fn_validate_line
