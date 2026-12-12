-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 3: one rejected insert for each constraint type, with the Oracle error.
-- Each test runs in its own block and is rolled back, so no real data changes.
-- Run with the sysdba connection (F5). Output appears in the Script Output panel.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;
SET SERVEROUTPUT ON

-- Test 1: PRIMARY KEY (pk_country). Insert a country_id that already exists.
BEGIN
  INSERT INTO country (country_id, country_name) VALUES (1, 'TEST COUNTRY PK');
  DBMS_OUTPUT.PUT_LINE('PK test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('PK test rejected (pk_country): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 2: UNIQUE (uq_country_country_name). Insert a country name that already exists.
BEGIN
  INSERT INTO country (country_id, country_name)
  SELECT 999, country_name FROM country WHERE country_id = 1;
  DBMS_OUTPUT.PUT_LINE('UNIQUE test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('UNIQUE test rejected (uq_country_country_name): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 3: NOT NULL (nn_country_country_name). Insert a country with no name.
BEGIN
  INSERT INTO country (country_id, country_name) VALUES (998, NULL);
  DBMS_OUTPUT.PUT_LINE('NOT NULL test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('NOT NULL test rejected (nn_country_country_name): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 4: FOREIGN KEY (fk_customer_country). Insert a customer in a country that does not exist.
BEGIN
  INSERT INTO customer (customer_id, country_id) VALUES ('CUST_TEST1', 9999);
  DBMS_OUTPUT.PUT_LINE('FK test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('FK test rejected (fk_customer_country): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 5: CHECK (ck_invoice_line_quantity). Insert a line with quantity 0.
BEGIN
  INSERT INTO invoice (invoice_no, invoice_datetime, customer_id)
  VALUES ('TEST_INV', SYSDATE, NULL);
  INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
  VALUES ('TEST_INV', 1, (SELECT MIN(stock_code) FROM product), 0, 1);
  DBMS_OUTPUT.PUT_LINE('CHECK quantity test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('CHECK quantity test rejected (ck_invoice_line_quantity): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 6: CHECK (ck_invoice_line_unit_price). Insert a negative unit price.
BEGIN
  INSERT INTO invoice (invoice_no, invoice_datetime, customer_id)
  VALUES ('TEST_INV', SYSDATE, NULL);
  INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
  VALUES ('TEST_INV', 1, (SELECT MIN(stock_code) FROM product), 1, -5);
  DBMS_OUTPUT.PUT_LINE('CHECK price test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('CHECK price test rejected (ck_invoice_line_unit_price): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 7: CHECK (ck_customer_customer_id). Insert a customer code that does not start with CUST.
BEGIN
  INSERT INTO customer (customer_id, country_id) VALUES ('BADCODE', 1);
  DBMS_OUTPUT.PUT_LINE('CHECK customer test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('CHECK customer test rejected (ck_customer_customer_id): ' || SQLERRM);
END;
/
ROLLBACK;

-- Test 8: PRIMARY KEY on the junction table (pk_invoice_line). Insert a duplicate (invoice_no, line_no).
BEGIN
  INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
  SELECT invoice_no, line_no, stock_code, 1, 1 FROM invoice_line WHERE ROWNUM = 1;
  DBMS_OUTPUT.PUT_LINE('PK junction test: NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('PK junction test rejected (pk_invoice_line): ' || SQLERRM);
END;
/
ROLLBACK;
