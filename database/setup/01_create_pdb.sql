-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Task 1: create, open and save the state of the pluggable database.
-- Run as SYSDBA in the root container (CDB$ROOT).
-- Also creates the admin user emmanuel_admin with the DBA role (Task 2).
-- If this fails with a file-location error, set DB_CREATE_FILE_DEST first.

ALTER SESSION SET CONTAINER = CDB$ROOT;

CREATE PLUGGABLE DATABASE wed_29597_emmanuel_stock_db
  ADMIN USER emmanuel_admin IDENTIFIED BY emmanuel
  ROLES = (DBA)
  FILE_NAME_CONVERT = ('C:\APP\ORACLE\ORADATA\ORCL\PDBSEED\',
                       'C:\APP\ORACLE\ORADATA\ORCL\WED_29597_EMMANUEL_STOCK_DB\');

ALTER PLUGGABLE DATABASE wed_29597_emmanuel_stock_db OPEN;

-- Open the PDB automatically after a restart of the CDB.
ALTER PLUGGABLE DATABASE wed_29597_emmanuel_stock_db SAVE STATE;

SELECT name, open_mode FROM v$pdbs WHERE name = 'WED_29597_EMMANUEL_STOCK_DB';
