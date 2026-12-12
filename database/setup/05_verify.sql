-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Task 6: verification queries. Run as SYSDBA. Include the output in screenshots/.

SET LINESIZE 200 PAGESIZE 100

-- 1. The PDB exists and is open.
SELECT name, open_mode FROM v$pdbs WHERE name = 'WED_29597_EMMANUEL_STOCK_DB';

-- 2. The admin user's default and temporary tablespaces.
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'EMMANUEL_ADMIN';

-- 3. Each tablespace with size, autoextend and maximum size (inside the PDB).
ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
COLUMN file_name FORMAT A60
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024) AS size_mb, autoextensible,
       ROUND(maxbytes/1024/1024) AS max_mb
FROM dba_data_files
WHERE tablespace_name IN ('STOCK_DATA', 'STOCK_IDX')
UNION ALL
SELECT tablespace_name, file_name,
       ROUND(bytes/1024/1024), autoextensible,
       ROUND(maxbytes/1024/1024)
FROM dba_temp_files
WHERE tablespace_name = 'STOCK_TEMP';

-- 4. Archive log mode of the database.
SELECT name, log_mode FROM v$database;
