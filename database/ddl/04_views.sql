-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 6: three views.
--   vw_sales_report             reporting view: joins five tables into one readable result
--   vw_daily_sales_summary      summary view: GROUP BY day, totals per day
--   vw_customer_country_ro      protected view: WITH READ ONLY, so it cannot be changed through the view

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- 1. Reporting view: one row per invoice line, with the customer's country and the line total.
CREATE OR REPLACE VIEW vw_sales_report AS
SELECT i.invoice_no,
       i.invoice_datetime,
       co.country_name,
       c.customer_id,
       l.line_no,
       p.stock_code,
       p.description,
       l.quantity,
       l.unit_price,
       l.quantity * l.unit_price AS line_total
FROM invoice i
JOIN invoice_line l ON l.invoice_no = i.invoice_no
JOIN product p      ON p.stock_code = l.stock_code
LEFT JOIN customer c ON c.customer_id = i.customer_id
LEFT JOIN country co ON co.country_id = c.country_id;

-- 2. Summary view: totals per day, using GROUP BY.
CREATE OR REPLACE VIEW vw_daily_sales_summary AS
SELECT TRUNC(i.invoice_datetime) AS sale_day,
       COUNT(DISTINCT i.invoice_no) AS invoice_count,
       COUNT(*)                     AS line_count,
       SUM(l.quantity * l.unit_price) AS total_value
FROM invoice i
JOIN invoice_line l ON l.invoice_no = i.invoice_no
GROUP BY TRUNC(i.invoice_datetime);

-- 3. Protected view: customers per country, WITH READ ONLY.
-- Read-only because it is a published summary: no insert, update or delete can go through it.
CREATE OR REPLACE VIEW vw_customer_country_ro AS
SELECT co.country_name,
       COUNT(c.customer_id) AS customer_count
FROM country co
LEFT JOIN customer c ON c.country_id = co.country_id
GROUP BY co.country_name
WITH READ ONLY;
