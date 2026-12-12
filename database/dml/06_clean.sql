-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 8: clean the staging data, and record how many rows each step changed.
-- Input:  stg_retail (all text, 1,067,371 rows from the two CSV files).
-- Output: clean_rows (trimmed, de-duplicated), country_map, cust_map, cleaning_log.
-- The staging table is not changed. Run this script once. To re-run, drop the
-- tables it creates first, as the DROP statements below do.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Remove earlier working tables, if they exist.
BEGIN EXECUTE IMMEDIATE 'DROP TABLE cleaning_log PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE clean_rows PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE country_map PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
BEGIN EXECUTE IMMEDIATE 'DROP TABLE cust_map PURGE'; EXCEPTION WHEN OTHERS THEN NULL; END;
/

-- The log: one row per cleaning step, with the number of rows it affected.
CREATE TABLE cleaning_log (
  step_no        NUMBER(3),
  step_name      VARCHAR2(150),
  rows_affected  NUMBER(12)
) TABLESPACE stock_data;

-- Step 1: raw rows.
INSERT INTO cleaning_log VALUES (1, 'Raw rows in staging (both CSV files)', (SELECT COUNT(*) FROM stg_retail));

-- Step 2: rows with leading or trailing spaces in any text column.
INSERT INTO cleaning_log VALUES (2, 'Rows with leading or trailing spaces (trimmed)',
  (SELECT COUNT(*) FROM stg_retail
   WHERE invoice <> TRIM(invoice) OR stock_code <> TRIM(stock_code)
      OR description <> TRIM(description) OR country <> TRIM(country)
      OR customer_id <> TRIM(customer_id)));

-- Step 3: build the trimmed, de-duplicated copy. Only exact duplicate rows are removed.
CREATE TABLE clean_rows AS
SELECT DISTINCT
       TRIM(invoice)      AS invoice_no,
       TRIM(stock_code)   AS stock_code,
       TRIM(description)  AS description,
       TRIM(quantity)     AS quantity_txt,
       TRIM(invoice_date) AS invoice_date_txt,
       TRIM(price)        AS price_txt,
       TRIM(customer_id)  AS customer_no,
       TRIM(country)      AS country_name
FROM stg_retail;

INSERT INTO cleaning_log VALUES (3, 'Exact duplicate rows removed',
  (SELECT COUNT(*) FROM stg_retail) - (SELECT COUNT(*) FROM clean_rows));

-- Step 4: values that do not match the expected format (checked, not changed).
INSERT INTO cleaning_log VALUES (4, 'Invoice date not in M/D/YYYY H:MI format',
  (SELECT COUNT(*) FROM clean_rows
   WHERE NOT REGEXP_LIKE(invoice_date_txt, '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4} [0-9]{1,2}:[0-9]{2}$')));
INSERT INTO cleaning_log VALUES (5, 'Quantity not a whole number',
  (SELECT COUNT(*) FROM clean_rows WHERE NOT REGEXP_LIKE(quantity_txt, '^-?[0-9]+$')));
INSERT INTO cleaning_log VALUES (6, 'Price not a number',
  (SELECT COUNT(*) FROM clean_rows WHERE NOT REGEXP_LIKE(price_txt, '^[0-9]+(\.[0-9]+)?$')));

-- Step 7: business rule checks (counted and kept, the design allows them).
INSERT INTO cleaning_log VALUES (7, 'Quantity equal to zero (rejected by ck_invoice_line_quantity)',
  (SELECT COUNT(*) FROM clean_rows WHERE quantity_txt = '0'));
INSERT INTO cleaning_log VALUES (8, 'Price equal to zero (kept, flagged for review)',
  (SELECT COUNT(*) FROM clean_rows WHERE price_txt IN ('0', '0.0', '0.00')));
INSERT INTO cleaning_log VALUES (9, 'Negative quantity (cancellation lines, kept with sign)',
  (SELECT COUNT(*) FROM clean_rows WHERE quantity_txt LIKE '-%'));
INSERT INTO cleaning_log VALUES (10, 'Invoice starts with C (cancellation invoice)',
  (SELECT COUNT(*) FROM clean_rows WHERE invoice_no LIKE 'C%'));

-- Step 11: missing values.
INSERT INTO cleaning_log VALUES (11, 'Missing customer ID (invoice loaded with NULL customer)',
  (SELECT COUNT(*) FROM clean_rows WHERE customer_no IS NULL OR customer_no = ''));
INSERT INTO cleaning_log VALUES (12, 'Missing description',
  (SELECT COUNT(*) FROM clean_rows WHERE description IS NULL OR description = ''));

-- Step 13: stock codes with more than one description (the smallest description is kept).
INSERT INTO cleaning_log VALUES (13, 'Stock codes with more than one description',
  (SELECT COUNT(*) FROM (SELECT stock_code FROM clean_rows GROUP BY stock_code
                         HAVING COUNT(DISTINCT description) > 1)));

-- Step 14: country spelling variants (same name, different case or spacing).
INSERT INTO cleaning_log VALUES (14, 'Country names that collapse to one name when case is ignored',
  (SELECT COUNT(*) FROM (SELECT UPPER(country_name) FROM clean_rows
                         GROUP BY UPPER(country_name)
                         HAVING COUNT(DISTINCT country_name) > 1)));

-- Lookup maps used by the load. Each source value gets one generated key.
CREATE TABLE country_map AS
SELECT ROW_NUMBER() OVER (ORDER BY country_name) AS country_id, country_name
FROM (SELECT DISTINCT country_name FROM clean_rows
      WHERE country_name IS NOT NULL AND country_name <> '');

CREATE TABLE cust_map AS
SELECT 'CUST_' || LPAD(ROW_NUMBER() OVER (ORDER BY customer_no), 5, '0') AS customer_code,
       customer_no
FROM (SELECT DISTINCT customer_no FROM clean_rows
      WHERE customer_no IS NOT NULL AND customer_no <> '');

INSERT INTO cleaning_log VALUES (15, 'Countries in the lookup map', (SELECT COUNT(*) FROM country_map));
INSERT INTO cleaning_log VALUES (16, 'Customers in the lookup map', (SELECT COUNT(*) FROM cust_map));

COMMIT;

-- Show the log.
COLUMN step_name FORMAT A70
SELECT step_no, step_name, rows_affected FROM cleaning_log ORDER BY step_no;
