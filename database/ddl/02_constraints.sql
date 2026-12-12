-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase IV Task 3 and Task 4: named constraints, enabled and validated.
-- Referential rules:
--   fk_customer_country      NO ACTION           a country with customers cannot be deleted
--   fk_invoice_customer      ON DELETE SET NULL  invoices stay if a customer is removed
--   fk_invoice_line_invoice  ON DELETE CASCADE   a line cannot exist without its invoice
--   fk_invoice_line_product  NO ACTION           a product with sales cannot be deleted

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- Primary keys (indexes in stock_idx)
ALTER TABLE country      ADD CONSTRAINT pk_country      PRIMARY KEY (country_id)            USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;
ALTER TABLE product      ADD CONSTRAINT pk_product      PRIMARY KEY (stock_code)            USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;
ALTER TABLE customer     ADD CONSTRAINT pk_customer     PRIMARY KEY (customer_id)           USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;
ALTER TABLE invoice      ADD CONSTRAINT pk_invoice      PRIMARY KEY (invoice_no)            USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;
ALTER TABLE invoice_line ADD CONSTRAINT pk_invoice_line PRIMARY KEY (invoice_no, line_no)   USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;

-- Unique: a country name appears once in the lookup table.
ALTER TABLE country ADD CONSTRAINT uq_country_country_name UNIQUE (country_name) USING INDEX TABLESPACE stock_idx ENABLE VALIDATE;

-- Foreign keys
ALTER TABLE customer ADD CONSTRAINT fk_customer_country
  FOREIGN KEY (country_id) REFERENCES country (country_id) ENABLE VALIDATE;

ALTER TABLE invoice ADD CONSTRAINT fk_invoice_customer
  FOREIGN KEY (customer_id) REFERENCES customer (customer_id) ON DELETE SET NULL ENABLE VALIDATE;

ALTER TABLE invoice_line ADD CONSTRAINT fk_invoice_line_invoice
  FOREIGN KEY (invoice_no) REFERENCES invoice (invoice_no) ON DELETE CASCADE ENABLE VALIDATE;

ALTER TABLE invoice_line ADD CONSTRAINT fk_invoice_line_product
  FOREIGN KEY (stock_code) REFERENCES product (stock_code) ENABLE VALIDATE;

-- Check constraints
ALTER TABLE customer ADD CONSTRAINT ck_customer_customer_id
  CHECK (customer_id LIKE 'CUST%') ENABLE VALIDATE;

ALTER TABLE invoice_line ADD CONSTRAINT ck_invoice_line_quantity
  CHECK (quantity <> 0) ENABLE VALIDATE;

ALTER TABLE invoice_line ADD CONSTRAINT ck_invoice_line_unit_price
  CHECK (unit_price >= 0) ENABLE VALIDATE;

-- Status of all constraints (name, type, table, status, validated)
SELECT constraint_name, constraint_type, table_name, status, validated
FROM dba_constraints
WHERE owner = 'EMMANUEL_ADMIN'
  AND table_name IN ('COUNTRY', 'PRODUCT', 'CUSTOMER', 'INVOICE', 'INVOICE_LINE')
ORDER BY table_name, constraint_type, constraint_name;
