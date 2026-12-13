-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Phase V package: customer registration rules, grouped in one place.
-- Public:  pr_register_customer (the only entry point other users need).
-- Private: fn_country_id and fn_is_valid_code. Hidden from other users, so
--          the rules can change without breaking callers.
-- Transaction: SAVEPOINT on entry, ROLLBACK TO on error. Does not commit.
-- Error codes: -20005 country not found, -20008 invalid customer code,
--              -20009 customer already exists.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

-- ---------- Package specification (public interface) ----------
CREATE OR REPLACE PACKAGE pkg_customer AS
  PROCEDURE pr_register_customer (
    p_customer_id  IN VARCHAR2,
    p_country_name IN VARCHAR2
  );
END pkg_customer;
/
SHOW ERRORS PACKAGE pkg_customer

-- ---------- Package body (implementation, including private code) ----------
CREATE OR REPLACE PACKAGE BODY pkg_customer AS

  -- PRIVATE: look up the country id for a country name.
  FUNCTION fn_country_id (p_country_name IN VARCHAR2) RETURN NUMBER
  IS
    v_country_id country.country_id%TYPE;
  BEGIN
    SELECT country_id INTO v_country_id
    FROM country
    WHERE country_name = p_country_name;
    RETURN v_country_id;
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE_APPLICATION_ERROR(-20005, 'Country not found: ' || p_country_name);
  END fn_country_id;

  -- PRIVATE: the customer code rule, the same as ck_customer_customer_id.
  FUNCTION fn_is_valid_code (p_customer_id IN VARCHAR2) RETURN BOOLEAN
  IS
  BEGIN
    RETURN p_customer_id IS NOT NULL
       AND LENGTH(p_customer_id) <= 10
       AND p_customer_id LIKE 'CUST%';
  END fn_is_valid_code;

  -- PUBLIC: register a new customer in a known country.
  PROCEDURE pr_register_customer (
    p_customer_id  IN VARCHAR2,
    p_country_name IN VARCHAR2
  )
  IS
    v_country_id country.country_id%TYPE;
  BEGIN
    SAVEPOINT sp_register_customer;

    IF NOT fn_is_valid_code(p_customer_id) THEN
      RAISE_APPLICATION_ERROR(-20008,
        'Customer code must start with CUST and be 10 characters or fewer.');
    END IF;

    v_country_id := fn_country_id(p_country_name);

    INSERT INTO customer (customer_id, country_id)
    VALUES (p_customer_id, v_country_id);

  EXCEPTION
    WHEN DUP_VAL_ON_INDEX THEN
      ROLLBACK TO sp_register_customer;
      RAISE_APPLICATION_ERROR(-20009, 'Customer already exists: ' || p_customer_id);
    WHEN OTHERS THEN
      ROLLBACK TO sp_register_customer;
      RAISE;
  END pr_register_customer;

END pkg_customer;
/
SHOW ERRORS PACKAGE BODY pkg_customer
