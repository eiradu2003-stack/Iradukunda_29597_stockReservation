-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase VI Task 2: function that checks whether a date is blocked by the rule.
-- Returns:
--   HOLIDAY  the date is in the HOLIDAYS table (checked first)
--   WEEKDAY  the date is Monday to Friday
--   WEEKEND  Saturday or Sunday (allowed)
-- Day names are read in English, so the result does not depend on the session language.
-- Run with the sysdba connection (F5).

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

CREATE OR REPLACE FUNCTION day_restriction (
  p_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
  v_count NUMBER;
  v_day   VARCHAR2(3);
BEGIN
  -- A holiday is checked first, so it is reported as HOLIDAY even on a weekday.
  SELECT COUNT(*) INTO v_count
  FROM holidays
  WHERE holiday_date = TRUNC(p_date);

  IF v_count > 0 THEN
    RETURN 'HOLIDAY';
  END IF;

  v_day := TO_CHAR(p_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');

  IF v_day IN ('SAT', 'SUN') THEN
    RETURN 'WEEKEND';
  END IF;

  RETURN 'WEEKDAY';
END day_restriction;
/

-- Test the function on fixed dates (Dec 2026 and a holiday example).
-- A date is blocked when the result is HOLIDAY or WEEKDAY.
SELECT DATE '2026-12-14' AS test_date, TO_CHAR(DATE '2026-12-14', 'DAY') AS day_name,
       day_restriction(DATE '2026-12-14') AS result FROM dual   -- Monday
UNION ALL SELECT DATE '2026-12-19', TO_CHAR(DATE '2026-12-19', 'DAY'),
       day_restriction(DATE '2026-12-19') FROM dual            -- Saturday
UNION ALL SELECT DATE '2026-12-20', TO_CHAR(DATE '2026-12-20', 'DAY'),
       day_restriction(DATE '2026-12-20') FROM dual;           -- Sunday
