-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 6: query each view and show its result.
-- Run after 04_views.sql and after the data is loaded (Phase IV Tasks 7 to 9).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Reporting view: first 20 lines.
SELECT * FROM vw_sales_report WHERE ROWNUM <= 20;

-- Summary view: totals per day.
SELECT * FROM vw_daily_sales_summary ORDER BY sale_day;

-- Protected view: customers per country.
SELECT * FROM vw_customer_country_ro ORDER BY country_name;
