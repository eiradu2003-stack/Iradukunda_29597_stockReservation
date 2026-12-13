-- ==========================================================
-- Name:          Iradukunda Emmanuel
-- Student ID:    29597
-- Group:         wed
-- Project:       Warehouse Stock Reservation (stock)
-- PDB name:      wed_29597_emmanuel_stock_db
-- ==========================================================
-- Analytics 2 of 4: running total and change from the previous day.
-- Business question: is sales value growing day by day, and how much did it move
-- since yesterday? A manager uses this to decide when to raise stock levels.
-- Window functions:
--   SUM(...) OVER (ORDER BY day ROWS UNBOUNDED PRECEDING)  -> running total
--   LAG(total) OVER (ORDER BY day)                          -> previous day's value
-- The percentage uses NULLIF so that a zero previous day gives NULL, not an error.

ALTER SESSION SET CONTAINER = wed_29597_emmanuel_stock_db;
ALTER SESSION SET CURRENT_SCHEMA = emmanuel_admin;

SELECT sale_day,
       ROUND(total_value, 2)                                   AS daily_value,
       ROUND(SUM(total_value) OVER (ORDER BY sale_day
             ROWS UNBOUNDED PRECEDING), 2)                     AS running_total,
       ROUND(total_value - LAG(total_value) OVER (ORDER BY sale_day), 2)
                                                               AS change_vs_previous_day,
       ROUND(100 * (total_value - LAG(total_value) OVER (ORDER BY sale_day))
             / NULLIF(LAG(total_value) OVER (ORDER BY sale_day), 0), 1)
                                                               AS pct_change_vs_previous_day
FROM vw_daily_sales_summary
ORDER BY sale_day;
