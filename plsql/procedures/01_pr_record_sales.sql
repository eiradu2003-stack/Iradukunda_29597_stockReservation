-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V procedure 1 of 4: record one product line of a sale.
-- Creates the invoice on first use, then adds the line.
-- Changes data: INSERT into INVOICE (new invoices only) and INVOICE_LINE.
-- Parameters: p_line_no is OUT, because the procedure assigns the next line number.
-- Transaction: a SAVEPOINT is taken on entry. Any error rolls back to it, so this
-- procedure never leaves half a sale behind. It does NOT commit: the caller commits,
-- so several sales can succeed or fail together.
-- Error codes: -20001 invalid line, -20003 unknown product, -20004 unknown customer,
--              -20007 invoice number invalid or belongs to another customer.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE PROCEDURE pr_record_sale (
  p_invoice_no  IN  VARCHAR2,
  p_customer_id IN  VARCHAR2,
  p_stock_code  IN  VARCHAR2,
  p_quantity    IN  NUMBER,
  p_unit_price  IN  NUMBER,
  p_line_no     OUT NUMBER
)
IS
  v_msg               VARCHAR2(200);
  v_count             NUMBER;
  v_invoice_customer  invoice.customer_id%TYPE;
BEGIN
  SAVEPOINT sp_record_sale;

  -- 1. Check the invoice number (column is VARCHAR2(10)).
  IF p_invoice_no IS NULL OR LENGTH(p_invoice_no) > 10 THEN
    RAISE_APPLICATION_ERROR(-20007, 'Invoice number is missing or longer than 10 characters.');
  END IF;

  -- 2. Check the quantity and price rules.
  v_msg := fn_validate_line(p_quantity, p_unit_price);
  IF v_msg <> 'OK' THEN
    RAISE_APPLICATION_ERROR(-20001, v_msg);
  END IF;

  -- 3. The product must exist.
  SELECT COUNT(*) INTO v_count FROM product WHERE stock_code = p_stock_code;
  IF v_count = 0 THEN
    RAISE_APPLICATION_ERROR(-20003, 'Product code does not exist: ' || p_stock_code);
  END IF;

  -- 4. The customer, if one is given, must exist.
  IF p_customer_id IS NOT NULL THEN
    SELECT COUNT(*) INTO v_count FROM customer WHERE customer_id = p_customer_id;
    IF v_count = 0 THEN
      RAISE_APPLICATION_ERROR(-20004, 'Customer does not exist: ' || p_customer_id);
    END IF;
  END IF;

  -- 5. Create the invoice on first use. An existing invoice must belong to the same customer.
  SELECT COUNT(*) INTO v_count FROM invoice WHERE invoice_no = p_invoice_no;
  IF v_count = 0 THEN
    INSERT INTO invoice (invoice_no, invoice_datetime, customer_id)
    VALUES (p_invoice_no, SYSDATE, p_customer_id);
  ELSE
    SELECT customer_id INTO v_invoice_customer
    FROM invoice
    WHERE invoice_no = p_invoice_no;

    IF NVL(v_invoice_customer, '#') <> NVL(p_customer_id, '#') THEN
      RAISE_APPLICATION_ERROR(-20007,
        'Invoice ' || p_invoice_no || ' belongs to a different customer.');
    END IF;
  END IF;

  -- 6. Next line number on this invoice, then the line itself.
  SELECT NVL(MAX(line_no), 0) + 1 INTO p_line_no
  FROM invoice_line
  WHERE invoice_no = p_invoice_no;

  INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
  VALUES (p_invoice_no, p_line_no, p_stock_code, p_quantity, p_unit_price);

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO sp_record_sale;
    RAISE;
END pr_record_sale;
/
SHOW ERRORS PROCEDURE pr_record_sale

SELECT owner, object_name, object_type, status
FROM dba_objects
WHERE object_name = 'FN_VALIDATE_LINE';
