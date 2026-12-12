-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 9: move the cleaned data into the five final tables.
-- Parent tables first (COUNTRY, PRODUCT, CUSTOMER), then child tables (INVOICE, INVOICE_LINE).
-- Input: clean_rows, created by 06_clean.sql.
-- Codes are derived here directly from clean_rows, with the same ordering everywhere,
-- so each country_id and customer_code is identical in every table that uses it.
-- Run once, with the sysdba connection (F5). To re-run, empty the five tables child-first.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Guard: stop if the cleaned data is empty.
DECLARE
  v_rows NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_rows FROM clean_rows;
  IF v_rows = 0 THEN
    RAISE_APPLICATION_ERROR(-20100, 'clean_rows is empty. Run 06_clean.sql first.');
  END IF;
END;
/

-- Skipped rows are counted in the log (step 17), so the difference is explained.
DELETE FROM cleaning_log WHERE step_no = 17;
INSERT INTO cleaning_log VALUES (17, 'Rows skipped at load (price not a number, or quantity zero)',
  (SELECT COUNT(*) FROM clean_rows
   WHERE NOT REGEXP_LIKE(price_txt, '^[0-9]+(\.[0-9]+)?$') OR quantity_txt = '0'));
COMMIT;

-- 1. COUNTRY: one row per country name.
INSERT INTO country (country_id, country_name)
SELECT ROW_NUMBER() OVER (ORDER BY country_name), country_name
FROM (SELECT DISTINCT country_name FROM clean_rows WHERE country_name IS NOT NULL);

-- 2. PRODUCT: one row per stock code, smallest description kept.
INSERT INTO product (stock_code, description)
SELECT stock_code, MIN(description)
FROM clean_rows
WHERE stock_code IS NOT NULL
GROUP BY stock_code;

-- 3. CUSTOMER: anonymised code per source customer, linked to its country.
INSERT INTO customer (customer_id, country_id)
SELECT 'CUST_' || LPAD(x.rn, 5, '0'), c.country_id
FROM (SELECT customer_no, MIN(country_name) AS country_name,
             ROW_NUMBER() OVER (ORDER BY customer_no) AS rn
      FROM clean_rows
      WHERE customer_no IS NOT NULL
      GROUP BY customer_no) x
JOIN country c ON c.country_name = x.country_name;

-- 4. INVOICE: customer_id is NULL when the source has no customer.
INSERT INTO invoice (invoice_no, invoice_datetime, customer_id)
SELECT r.invoice_no,
       MIN(TO_DATE(r.invoice_date_txt, 'MM/DD/YYYY HH24:MI')),
       MIN(m.code)
FROM clean_rows r
LEFT JOIN (SELECT customer_no,
                  'CUST_' || LPAD(ROW_NUMBER() OVER (ORDER BY customer_no), 5, '0') AS code
           FROM (SELECT DISTINCT customer_no FROM clean_rows WHERE customer_no IS NOT NULL)) m
       ON m.customer_no = r.customer_no
GROUP BY r.invoice_no;

-- 5. INVOICE_LINE: skips zero quantities and non-numeric prices (log steps 6, 7 and 17).
INSERT INTO invoice_line (invoice_no, line_no, stock_code, quantity, unit_price)
SELECT invoice_no,
       ROW_NUMBER() OVER (PARTITION BY invoice_no ORDER BY stock_code, quantity_txt, price_txt),
       stock_code,
       TO_NUMBER(quantity_txt),
       TO_NUMBER(price_txt)
FROM clean_rows
WHERE quantity_txt <> '0'
  AND REGEXP_LIKE(price_txt, '^[0-9]+(\.[0-9]+)?$');

COMMIT;

-- Update the map counts in the log (steps 15 and 16) with the real numbers.
DELETE FROM cleaning_log WHERE step_no IN (15, 16);
INSERT INTO cleaning_log VALUES (15, 'Countries loaded (distinct country names)',
  (SELECT COUNT(*) FROM country));
INSERT INTO cleaning_log VALUES (16, 'Customers loaded (distinct customer codes)',
  (SELECT COUNT(*) FROM customer));
COMMIT;

-- Final row counts.
SELECT 'COUNTRY' AS tbl, COUNT(*) AS n FROM country
UNION ALL SELECT 'PRODUCT', COUNT(*) FROM product
UNION ALL SELECT 'CUSTOMER', COUNT(*) FROM customer
UNION ALL SELECT 'INVOICE', COUNT(*) FROM invoice
UNION ALL SELECT 'INVOICE_LINE', COUNT(*) FROM invoice_line;
