-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 7: staging table. Every column is text, so no row is rejected on load.
-- The raw file is not edited. It is exported to CSV, and the CSV is loaded here.
-- Load method: SQL Developer Import Data wizard (see the steps given with this file).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE TABLE stg_retail (
  invoice       VARCHAR2(40),
  stock_code    VARCHAR2(40),
  description   VARCHAR2(400),
  quantity      VARCHAR2(40),
  invoice_date  VARCHAR2(40),
  price         VARCHAR2(40),
  customer_id   VARCHAR2(40),
  country       VARCHAR2(100)
) TABLESPACE stock_data;

-- Row count after the load. It must equal the row count of the CSV file.
SELECT COUNT(*) AS staging_rows FROM stg_retail;
