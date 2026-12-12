-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 3: create the tables in the data tablespace (stock_data).
-- Design: docs/design/normalization.md (3NF).
-- Parent tables are created before child tables.
-- NOT NULL constraints are named inline, so no system-generated names are used.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Lookup: each country name stored once.
CREATE TABLE country (
  country_id    NUMBER(4)     CONSTRAINT nn_country_country_id   NOT NULL,
  country_name  VARCHAR2(60)  CONSTRAINT nn_country_country_name NOT NULL
) TABLESPACE stock_data;

-- Product: one row per stock code, with its description.
CREATE TABLE product (
  stock_code    VARCHAR2(20)  CONSTRAINT nn_product_stock_code NOT NULL,
  description   VARCHAR2(200)
) TABLESPACE stock_data;

-- Customer: anonymised code (CUST_xxx), linked to one country.
CREATE TABLE customer (
  customer_id   VARCHAR2(10)  CONSTRAINT nn_customer_customer_id NOT NULL,
  country_id    NUMBER(4)     CONSTRAINT nn_customer_country_id   NOT NULL
) TABLESPACE stock_data;

-- Invoice: one sale event. customer_id is empty for some source rows.
CREATE TABLE invoice (
  invoice_no        VARCHAR2(10)  CONSTRAINT nn_invoice_invoice_no       NOT NULL,
  invoice_datetime  DATE          CONSTRAINT nn_invoice_invoice_datetime NOT NULL,
  customer_id       VARCHAR2(10)
) TABLESPACE stock_data;

-- Junction table: one row per line of an invoice (many-to-many between INVOICE and PRODUCT).
-- line_no is needed because the same product can appear on two lines of one invoice.
CREATE TABLE invoice_line (
  invoice_no  VARCHAR2(10)  CONSTRAINT nn_invoice_line_invoice_no  NOT NULL,
  line_no     NUMBER(4)     CONSTRAINT nn_invoice_line_line_no     NOT NULL,
  stock_code  VARCHAR2(20)  CONSTRAINT nn_invoice_line_stock_code  NOT NULL,
  quantity    NUMBER(6)     CONSTRAINT nn_invoice_line_quantity    NOT NULL,
  unit_price  NUMBER(10,2)  CONSTRAINT nn_invoice_line_unit_price  NOT NULL
) TABLESPACE stock_data;
