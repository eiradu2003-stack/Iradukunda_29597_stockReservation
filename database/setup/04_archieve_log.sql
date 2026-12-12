-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Task 4: archive log mode.
-- Archive logging is a container (CDB) setting, not a PDB setting. Its mode applies to
-- the whole database, and changing it needs SYSDBA access and a restart of the entire CDB.
-- Therefore a single PDB cannot be switched to ARCHIVELOG on its own. The database
-- must be restarted as a whole, which affects every PDB in the CDB.
-- Show the current mode first. Run in the root container.

SELECT name, log_mode FROM v$database;
ARCHIVE LOG LIST;

-- ---------------------------------------------------------------
-- Enable ARCHIVELOG: ONLY on your own local installation.
-- Do NOT run this block on the shared lab server.
-- ---------------------------------------------------------------
-- SHUTDOWN IMMEDIATE;
-- STARTUP MOUNT;
-- ALTER DATABASE ARCHIVELOG;
-- ALTER DATABASE OPEN;
-- ALTER PLUGGABLE DATABASE ALL OPEN;
-- SELECT name, log_mode FROM v$database;
