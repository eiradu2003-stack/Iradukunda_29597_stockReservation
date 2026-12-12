-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 5: indexes, stored in the index tablespace (stock_idx).
-- Every foreign key column is indexed, because Oracle does not index them automatically.
-- Justification is one line per index.
-- Primary keys already create indexes: pk_invoice_line (invoice_no, line_no) covers
-- the invoice_no foreign key, so it does not need its own index.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Foreign key: customer.country_id (joins CUSTOMER to COUNTRY; a country delete scans customers).
CREATE INDEX idx_customer_country_id ON customer (country_id) TABLESPACE stock_idx;

-- Foreign key: invoice.customer_id (joins INVOICE to CUSTOMER; customer delete sets these to NULL).
CREATE INDEX idx_invoice_customer_id ON invoice (customer_id) TABLESPACE stock_idx;

-- Foreign key: invoice_line.stock_code (joins INVOICE_LINE to PRODUCT; product delete checks lines).
CREATE INDEX idx_invoice_line_stock_code ON invoice_line (stock_code) TABLESPACE stock_idx;

-- Composite: invoices by date and customer (reports filter by period and customer together).
CREATE INDEX idx_invoice_datetime_customer ON invoice (invoice_datetime, customer_id) TABLESPACE stock_idx;

-- Function-based: case-insensitive product search on the description.
CREATE INDEX idx_product_description_upper ON product (UPPER(description)) TABLESPACE stock_idx;

-- Show all indexes on the project tables, with their tablespace.
SELECT index_name, table_name, index_type, tablespace_name
FROM dba_indexes
WHERE owner = 'EMMANUEL_ADMIN'
ORDER BY table_name, index_name;
