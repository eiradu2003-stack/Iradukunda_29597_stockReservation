-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Analytics 3 of 4: compare each invoice with the same customer's previous invoice.
-- Business question: how many days pass between one customer's orders? Short gaps
-- show repeat buyers who may need reserved stock; long gaps show customers at risk.
-- Window function: LAG(invoice_datetime) OVER (PARTITION BY customer ORDER BY date).
-- Subtracting two DATE values gives the gap in days.
-- The first invoice of each customer has no previous invoice, so its gap is NULL.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

SELECT customer_id,
       invoice_no,
       invoice_datetime,
       ROUND(invoice_datetime
             - LAG(invoice_datetime) OVER (PARTITION BY customer_id ORDER BY invoice_datetime),
             1) AS days_since_previous_order
FROM invoice
WHERE customer_id IS NOT NULL
ORDER BY customer_id, invoice_datetime;
