-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V tests. Every subprogram gets normal, boundary and invalid tests, and a
-- rollback proof. Each line prints: id | what is tested | expected | actual | PASS/FAIL.
-- Every change is rolled back at the end, so no test data is kept.
-- Run as SYSDBA (F5), with the Script Output panel open.

SET SERVEROUTPUT ON SIZE UNLIMITED
ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

DECLARE
  -- Prints one result line.
  PROCEDURE report (p_id VARCHAR2, p_desc VARCHAR2, p_exp VARCHAR2, p_act VARCHAR2) IS
  BEGIN
    DBMS_OUTPUT.PUT_LINE(RPAD(p_id, 5) || RPAD(p_desc, 48)
      || 'expected: ' || RPAD(p_exp, 34) || 'actual: ' || RPAD(p_act, 34)
      || CASE WHEN p_exp = p_act THEN 'PASS' ELSE 'FAIL' END);
  END report;

  v_cust    customer.customer_id%TYPE;
  v_cust2   customer.customer_id%TYPE;
  v_prod    product.stock_code%TYPE;
  v_line    NUMBER;
  v_removed NUMBER;
  v_deleted NUMBER;
  v_count   NUMBER;
  v_before  NUMBER;
  v_after   NUMBER;
  v_act     VARCHAR2(200);
BEGIN
  SELECT MIN(customer_id), MAX(customer_id) INTO v_cust, v_cust2 FROM customer;
  SELECT MIN(stock_code) INTO v_prod FROM product;

  DBMS_OUTPUT.PUT_LINE('--- Functions ---');

  v_act := fn_validate_line(2, 1.25);
  report('F1', 'normal line (quantity 2, price 1.25)', 'OK', v_act);

  report('F2', 'boundary: quantity zero is rejected', 'Quantity cannot be zero.',
         fn_validate_line(0, 1));

  report('F3', 'invalid: quantity not a whole number', 'Quantity must be a whole number.',
         fn_validate_line(1.5, 1));

  report('F4', 'boundary: price zero is allowed', 'OK', fn_validate_line(1, 0));

  report('F5', 'invalid: negative price', 'Unit price must be zero or more.',
         fn_validate_line(1, -0.01));

  report('F6', 'invalid: price with three decimals',
         'Unit price can have at most two decimal places.', fn_validate_line(1, 1.234));

  report('F7', 'line total 3 x 1.25', '3.75', TO_CHAR(fn_line_total(3, 1.25)));

  v_act := 'no error';
  BEGIN
    v_act := TO_CHAR(fn_customer_spend('CUST_NOBODY'));
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('F8', 'invalid: unknown customer in spend lookup', '-20004', v_act);

  DBMS_OUTPUT.PUT_LINE('--- Procedures: pr_record_sale ---');

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', v_cust, v_prod, 2, 1.25, v_line);
    v_act := TO_CHAR(v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P1', 'normal: new invoice, first line', '1', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', v_cust, v_prod, 1, 2.5, v_line);
    v_act := TO_CHAR(v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P2', 'normal: second line on same invoice', '2', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', v_cust, v_prod, 0, 1.25, v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P3', 'invalid: quantity zero rejected', '-20001', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', v_cust, 'NOPE', 1, 1.25, v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P4', 'invalid: product code does not exist', '-20003', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', 'CUST_NOBODY', v_prod, 1, 1.25, v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P5', 'invalid: customer does not exist', '-20004', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_01', v_cust2, v_prod, 1, 1.25, v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P6', 'invalid: invoice belongs to another customer', '-20007', v_act);

  v_act := 'no error';
  BEGIN
    pr_record_sale('TEST_P5_LONG_INVOICE', v_cust, v_prod, 1, 1.25, v_line);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P7', 'invalid: invoice number longer than 10', '-20007', v_act);

  DBMS_OUTPUT.PUT_LINE('--- Procedures: pr_cancel_invoice ---');

  v_removed := 0;
  v_act := 'no error';
  BEGIN
    pr_cancel_invoice('TEST_P5_01', v_removed);
    v_act := TO_CHAR(v_removed);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P8', 'normal: cancel invoice with 2 lines', '2', v_act);

  v_removed := 0;
  v_act := 'no error';
  BEGIN
    pr_cancel_invoice('TEST_P5_NONE', v_removed);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('P9', 'invalid: cancel an invoice that does not exist', '-20006', v_act);

  DBMS_OUTPUT.PUT_LINE('--- Package: pkg_customer ---');

  v_act := 'no error';
  BEGIN
    pkg_customer.pr_register_customer('CUST_P5TST', 'United Kingdom');
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('K1', 'normal: register new customer', 'no error', v_act);

  v_act := 'no error';
  BEGIN
    pkg_customer.pr_register_customer('CUST_P5TST', 'United Kingdom');
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('K2', 'invalid: customer already exists', '-20009', v_act);

  v_act := 'no error';
  BEGIN
    pkg_customer.pr_register_customer('BAD', 'United Kingdom');
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('K3', 'invalid: customer code without CUST prefix', '-20008', v_act);

  v_act := 'no error';
  BEGIN
    pkg_customer.pr_register_customer('CUST_P5XX', 'Atlantis');
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('K4', 'invalid: country does not exist', '-20005', v_act);

  v_act := TO_CHAR(fn_customer_spend('CUST_P5TST'));
  report('K5', 'boundary: customer with no invoices has zero spend', '0', v_act);

  DBMS_OUTPUT.PUT_LINE('--- Procedure: pr_purge_dormant_customers (bulk) ---');

  v_deleted := NULL;
  v_act := 'no error';
  BEGIN
    pr_purge_dormant_customers(v_deleted);
  EXCEPTION WHEN OTHERS THEN
    v_act := TO_CHAR(SQLCODE);
  END;
  report('U1', 'normal: bulk purge runs without error', 'no error', v_act);
  DBMS_OUTPUT.PUT_LINE('      dormant customers deleted in this run: ' || v_deleted);

  SELECT COUNT(*) INTO v_count FROM customer WHERE customer_id = 'CUST_P5TST';
  report('U2', 'purge removed the dormant test customer', '0', TO_CHAR(v_count));

  DBMS_OUTPUT.PUT_LINE('--- Transaction: failure part-way leaves data unchanged ---');

  SELECT COUNT(*) INTO v_before FROM invoice_line WHERE invoice_no = 'TEST_P5_RB';
  SAVEPOINT sp_caller;
  BEGIN
    pr_record_sale('TEST_P5_RB', v_cust, v_prod, 1, 1, v_line);   -- succeeds
    pr_record_sale('TEST_P5_RB', v_cust, 'NOPE', 1, 1, v_line);    -- fails
  EXCEPTION WHEN OTHERS THEN
    ROLLBACK TO sp_caller;   -- undo the successful sale as well
  END;
  SELECT COUNT(*) INTO v_after FROM invoice_line WHERE invoice_no = 'TEST_P5_RB';
  report('R1', 'caller: 1st sale ok, 2nd fails, rollback to savepoint',
         'lines before = lines after',
         CASE WHEN v_after = v_before THEN 'lines before = lines after' ELSE 'data changed' END);

  -- Undo every test change. Nothing from this script is kept.
  ROLLBACK;
  DBMS_OUTPUT.PUT_LINE('All test changes rolled back. No test rows were kept.');
END;
/
