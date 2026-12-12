-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Task 2: confirm the admin user and its DBA role inside the PDB.
-- Task 5: set the EM Express HTTPS port to 5597 (last two digits of 29597).
-- Run as SYSDBA.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;

-- Make sure the admin user exists and has the DBA role (idempotent).
DECLARE
  v_count NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_count FROM dba_users WHERE username = 'EMMANUEL_ADMIN';
  IF v_count = 0 THEN
    EXECUTE IMMEDIATE 'CREATE USER emmanuel_admin IDENTIFIED BY emmanuel';
  END IF;
END;
/
GRANT DBA TO emmanuel_admin;

-- Task 5: EM Express HTTPS port for this PDB.
EXEC DBMS_XDB_CONFIG.SETHTTPSPORT(5597);

SELECT username, account_status FROM dba_users WHERE username = 'EMMANUEL_ADMIN';
SELECT granted_role FROM dba_role_privs WHERE grantee = 'EMMANUEL_ADMIN';
