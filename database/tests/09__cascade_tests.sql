-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 4: demonstrate each delete rule by deleting a parent row and showing
-- what happened to its child rows. Every test is rolled back, so no real data changes.
-- Run with the sysdba connection (F5).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;
SET SERVEROUTPUT ON

-- Rule 1: ON DELETE CASCADE (fk_invoice_line_invoice).
-- Deleting an invoice should delete its lines.
INSERT INTO invoice (invoice_no, invoice_datetime, customer_id) VALUES ('TEST_CASC', SYSDATE, NULL);
INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
VALUES ('TEST_CASC', 1, (SELECT MIN(stock_code) FROM product), 2, 3);
INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
VALUES ('TEST_CASC', 2, (SELECT MIN(stock_code) FROM product), 1, 4);

SELECT 'CASCADE: lines before delete' AS step, COUNT(*) AS n FROM invoice_line WHERE invoice_no = 'TEST_CASC';
DELETE FROM invoice WHERE invoice_no = 'TEST_CASC';
SELECT 'CASCADE: lines after deleting the invoice' AS step, COUNT(*) AS n FROM invoice_line WHERE invoice_no = 'TEST_CASC';
ROLLBACK;

-- Rule 2: ON DELETE SET NULL (fk_invoice_customer).
-- Deleting a customer should keep the invoice and set its customer_id to NULL.
INSERT INTO customer (customer_id, country_id) VALUES ('CUST_TSETNULL', 1);
INSERT INTO invoice (invoice_no, invoice_datetime, customer_id) VALUES ('TEST_SETN', SYSDATE, 'CUST_TSETNULL');

SELECT 'SET NULL: invoice customer before delete' AS step, customer_id AS value FROM invoice WHERE invoice_no = 'TEST_SETN';
DELETE FROM customer WHERE customer_id = 'CUST_TSETNULL';
SELECT 'SET NULL: invoice still exists, customer now' AS step,
       NVL(customer_id, '(NULL)') AS value
FROM invoice WHERE invoice_no = 'TEST_SETN';
ROLLBACK;

-- Rule 3: NO ACTION (fk_customer_country).
-- Deleting a country that still has customers should be rejected.
BEGIN
  DELETE FROM country WHERE country_id = (SELECT MIN(country_id) FROM customer);
  DBMS_OUTPUT.PUT_LINE('NO ACTION (country): delete NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('NO ACTION (country): delete rejected by fk_customer_country: ' || SQLERRM);
END;
/
ROLLBACK;

-- Rule 3b: NO ACTION (fk_invoice_line_product).
-- Deleting a product that has sales should be rejected.
BEGIN
  DELETE FROM product WHERE stock_code = (SELECT MIN(stock_code) FROM invoice_line);
  DBMS_OUTPUT.PUT_LINE('NO ACTION (product): delete NOT rejected (unexpected)');
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('NO ACTION (product): delete rejected by fk_invoice_line_product: ' || SQLERRM);
END;
/
ROLLBACK;
