-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 10: validate and test the loaded data.
-- 1. Row counts reconcile: staging -> cleaned -> final, with each difference explained.
-- 2. No child row is missing its parent (no orphans).
-- 3. Every constraint is ENABLED and VALIDATED.
-- 4. Queries with joins, GROUP BY and subqueries.
-- 5. Summary: every check with PASS or FAIL.
-- Run with the sysdba connection (F5).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

SET LINESIZE 200 PAGESIZE 100
COLUMN check_name FORMAT A60
COLUMN result FORMAT A8

-- 1. Row-count reconciliation. The difference at each step is taken from cleaning_log.
SELECT 'Staging rows' AS item, (SELECT COUNT(*) FROM stg_retail) AS n FROM dual
UNION ALL SELECT 'Exact duplicates removed (log step 3)',
  (SELECT rows_affected FROM cleaning_log WHERE step_no = 3) FROM dual
UNION ALL SELECT 'Cleaned rows (clean_rows)', (SELECT COUNT(*) FROM clean_rows) FROM dual
UNION ALL SELECT 'Rows skipped at load (log step 17)',
  (SELECT rows_affected FROM cleaning_log WHERE step_no = 17) FROM dual
UNION ALL SELECT 'Expected INVOICE_LINE rows (cleaned - skipped)',
  (SELECT COUNT(*) FROM clean_rows) - (SELECT rows_affected FROM cleaning_log WHERE step_no = 17) FROM dual
UNION ALL SELECT 'Actual INVOICE_LINE rows', (SELECT COUNT(*) FROM invoice_line) FROM dual;

-- 2. Orphan checks. Every result must be 0.
SELECT 'Orphan: invoice_line with no invoice' AS check_name,
       (SELECT COUNT(*) FROM invoice_line l WHERE NOT EXISTS
          (SELECT 1 FROM invoice i WHERE i.invoice_no = l.invoice_no)) AS n FROM dual
UNION ALL SELECT 'Orphan: invoice_line with no product',
       (SELECT COUNT(*) FROM invoice_line l WHERE NOT EXISTS
          (SELECT 1 FROM product p WHERE p.stock_code = l.stock_code)) FROM dual
UNION ALL SELECT 'Orphan: invoice with a customer that does not exist',
       (SELECT COUNT(*) FROM invoice i WHERE i.customer_id IS NOT NULL AND NOT EXISTS
          (SELECT 1 FROM customer c WHERE c.customer_id = i.customer_id)) FROM dual
UNION ALL SELECT 'Orphan: customer with no country',
       (SELECT COUNT(*) FROM customer c WHERE NOT EXISTS
          (SELECT 1 FROM country co WHERE co.country_id = c.country_id)) FROM dual;

-- 3. Constraint status. Every row must show ENABLED and VALIDATED.
SELECT constraint_name, constraint_type, table_name, status, validated
FROM dba_constraints
WHERE owner = 'EMMANUEL_ADMIN'
  AND table_name IN ('COUNTRY', 'PRODUCT', 'CUSTOMER', 'INVOICE', 'INVOICE_LINE')
ORDER BY table_name, constraint_type, constraint_name;

-- 4a. JOIN: sales value per country (joins five tables).
SELECT co.country_name,
       COUNT(DISTINCT i.invoice_no)            AS invoices,
       ROUND(SUM(l.quantity * l.unit_price), 2) AS total_value
FROM country co
JOIN customer c      ON c.country_id = co.country_id
JOIN invoice i       ON i.customer_id = c.customer_id
JOIN invoice_line l  ON l.invoice_no = i.invoice_no
GROUP BY co.country_name
ORDER BY total_value DESC
FETCH FIRST 10 ROWS ONLY;

-- 4b. GROUP BY with HAVING: products sold on at least 1,000 lines.
SELECT p.stock_code, p.description, COUNT(*) AS lines_sold
FROM invoice_line l
JOIN product p ON p.stock_code = l.stock_code
GROUP BY p.stock_code, p.description
HAVING COUNT(*) >= 1000
ORDER BY lines_sold DESC
FETCH FIRST 10 ROWS ONLY;

-- 4c. Subquery: customers whose total spend is above the average customer spend.
SELECT customer_id, ROUND(total_spend, 2) AS total_spend
FROM (SELECT i.customer_id, SUM(l.quantity * l.unit_price) AS total_spend
      FROM invoice i JOIN invoice_line l ON l.invoice_no = i.invoice_no
      WHERE i.customer_id IS NOT NULL
      GROUP BY i.customer_id)
WHERE total_spend > (SELECT AVG(s) FROM (SELECT SUM(l2.quantity * l2.unit_price) AS s
                                         FROM invoice i2 JOIN invoice_line l2 ON l2.invoice_no = i2.invoice_no
                                         WHERE i2.customer_id IS NOT NULL
                                         GROUP BY i2.customer_id))
ORDER BY total_spend DESC
FETCH FIRST 10 ROWS ONLY;

-- 4d. The three views return rows.
SELECT 'vw_sales_report' AS view_name, COUNT(*) AS rows_returned FROM vw_sales_report
UNION ALL SELECT 'vw_daily_sales_summary', COUNT(*) FROM vw_daily_sales_summary
UNION ALL SELECT 'vw_customer_country_ro', COUNT(*) FROM vw_customer_country_ro;

-- 5. Summary: each check, with PASS or FAIL.
SELECT 'No orphan invoice_line rows' AS check_name,
       CASE WHEN (SELECT COUNT(*) FROM invoice_line l WHERE NOT EXISTS
                    (SELECT 1 FROM invoice i WHERE i.invoice_no = l.invoice_no)) = 0
            THEN 'PASS' ELSE 'FAIL' END AS result FROM dual
UNION ALL SELECT 'No orphan invoice_line rows without a product',
       CASE WHEN (SELECT COUNT(*) FROM invoice_line l WHERE NOT EXISTS
                    (SELECT 1 FROM product p WHERE p.stock_code = l.stock_code)) = 0
            THEN 'PASS' ELSE 'FAIL' END FROM dual
UNION ALL SELECT 'Every invoice customer exists',
       CASE WHEN (SELECT COUNT(*) FROM invoice i WHERE i.customer_id IS NOT NULL AND NOT EXISTS
                    (SELECT 1 FROM customer c WHERE c.customer_id = i.customer_id)) = 0
            THEN 'PASS' ELSE 'FAIL' END FROM dual
UNION ALL SELECT 'Every customer has a country',
       CASE WHEN (SELECT COUNT(*) FROM customer c WHERE NOT EXISTS
                    (SELECT 1 FROM country co WHERE co.country_id = c.country_id)) = 0
            THEN 'PASS' ELSE 'FAIL' END FROM dual
UNION ALL SELECT 'INVOICE_LINE count matches cleaned rows minus skipped',
       CASE WHEN (SELECT COUNT(*) FROM invoice_line) =
                 (SELECT COUNT(*) FROM clean_rows) - (SELECT rows_affected FROM cleaning_log WHERE step_no = 17)
            THEN 'PASS' ELSE 'FAIL' END FROM dual
UNION ALL SELECT 'Every constraint is ENABLED and VALIDATED',
       CASE WHEN (SELECT COUNT(*) FROM dba_constraints
                  WHERE owner = 'EMMANUEL_ADMIN' AND table_name IN ('COUNTRY','PRODUCT','CUSTOMER','INVOICE','INVOICE_LINE')
                    AND (status <> 'ENABLED' OR validated <> 'VALIDATED')) = 0
            THEN 'PASS' ELSE 'FAIL' END FROM dual;
