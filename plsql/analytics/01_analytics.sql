-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Analytics 1 of 4: RANK (DENSE_RANK) the products by revenue inside each country.
-- Business question: which three products earn the most in each country, so that
-- stock for those products is kept in reserve first?
-- Window function: DENSE_RANK() OVER (PARTITION BY country ORDER BY revenue DESC).
-- Ties share a rank, and no rank number is skipped, so the top three are clear.
-- Data handling:
--   - POST (postage) and D (discount) are not products, so they are left out.
--   - A description of "?" is a placeholder in the source data. It is shown as
--     "(unknown name)" instead of being ranked as a product name.
ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

SELECT country_name,
       product_name,
       product_revenue,
       revenue_rank
FROM (
  SELECT country_name,
         product_name,
         product_revenue,
         DENSE_RANK() OVER (PARTITION BY country_name ORDER BY product_revenue DESC) AS revenue_rank
  FROM (
    SELECT country_name,
           product_name,
           ROUND(SUM(line_total), 2) AS product_revenue
    FROM (
      SELECT country_name,
             line_total,
             CASE
               WHEN description IS NULL OR TRIM(description) = '?' THEN '(unknown name)'
               ELSE TRIM(description)
             END AS product_name
      FROM vw_sales_report
      WHERE country_name IS NOT NULL
        AND stock_code NOT IN ('POST', 'D')
    )
    GROUP BY country_name, product_name
  )
)
WHERE revenue_rank <= 3
ORDER BY country_name, revenue_rank, product_name;
