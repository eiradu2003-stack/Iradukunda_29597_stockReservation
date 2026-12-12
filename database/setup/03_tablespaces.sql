-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Shows tablespace_name, contents and status for the project tablespaces.
-- Run in the PDB as SYSDBA, after 03_tablespaces.sql.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;

SET LINESIZE 200 PAGESIZE 100
COLUMN tablespace_name FORMAT A20
COLUMN contents FORMAT A12
COLUMN status FORMAT A10

SELECT tablespace_name, contents, status
FROM dba_tablespaces
WHERE tablespace_name IN ('STOCK_DATA', 'STOCK_IDX', 'STOCK_TEMP')
ORDER BY tablespace_name;
