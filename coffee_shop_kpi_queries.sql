-- =====================================================================
-- COFFEE SHOP SALES ANALYSIS: SQL QUERIES (MySQL)
-- Table  : coffeeshop
-- Columns: transaction_id, transaction_date, transaction_time,
--          transaction_qty, store_id, store_location, product_id,
--          unit_price, product_category, product_type, product_detail
-- Period : Jan-Jun 2023 (149,116 transactions)
-- Sales  = unit_price * transaction_qty
-- Change the month number / dates below to look at any other month.
-- =====================================================================


-- =====================================================================
-- 1. KPI REQUIREMENTS
-- =====================================================================

-- 1.1 Total sales for one month (example: March 2023)
SELECT ROUND(SUM(unit_price * transaction_qty)) AS total_sales
FROM coffeeshop
WHERE transaction_date >= '2023-03-01'
  AND transaction_date <  '2023-04-01';

-- 1.2 Total sales: month-over-month (MoM) % change (April vs May)
-- LAG() fetches the previous month's sales so we can compare in one query
SELECT
    MONTH(transaction_date) AS current_month,
    ROUND(SUM(unit_price * transaction_qty)) AS total_sales,
    (SUM(unit_price * transaction_qty)
      - LAG(SUM(unit_price * transaction_qty)) OVER (ORDER BY MONTH(transaction_date)))
    / LAG(SUM(unit_price * transaction_qty)) OVER (ORDER BY MONTH(transaction_date))
    * 100 AS mom_increase_pct
FROM coffeeshop
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);

-- 1.3 Total orders for one month (example: May 2023)
SELECT COUNT(transaction_id) AS total_orders
FROM coffeeshop
WHERE transaction_date >= '2023-05-01'
  AND transaction_date <  '2023-06-01';

-- 1.4 Total orders: MoM % change (April vs May)
SELECT
    MONTH(transaction_date) AS month_no,
    COUNT(transaction_id)   AS total_orders,
    (COUNT(transaction_id)
      - LAG(COUNT(transaction_id)) OVER (ORDER BY MONTH(transaction_date)))
    / LAG(COUNT(transaction_id)) OVER (ORDER BY MONTH(transaction_date))
    * 100 AS mom_change_pct
FROM coffeeshop
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);

-- 1.5 Total quantity sold for one month (example: May 2023)
SELECT SUM(transaction_qty) AS total_quantity_sold
FROM coffeeshop
WHERE transaction_date >= '2023-05-01'
  AND transaction_date <  '2023-06-01';

-- 1.6 Total quantity sold: MoM % change (April vs May)
SELECT
    MONTH(transaction_date)  AS month_no,
    SUM(transaction_qty)     AS total_quantity_sold,
    (SUM(transaction_qty)
      - LAG(SUM(transaction_qty)) OVER (ORDER BY MONTH(transaction_date)))
    / LAG(SUM(transaction_qty)) OVER (ORDER BY MONTH(transaction_date))
    * 100 AS mom_change_pct
FROM coffeeshop
WHERE MONTH(transaction_date) IN (4, 5)
GROUP BY MONTH(transaction_date)
ORDER BY MONTH(transaction_date);


-- =====================================================================
-- 2. DASHBOARD QUERIES
-- =====================================================================

-- 2.1 Calendar heat map: orders, quantity and sales for one day
SELECT
    COUNT(transaction_id)                              AS total_orders,
    SUM(transaction_qty)                               AS total_quantity,
    ROUND(SUM(unit_price * transaction_qty))           AS total_sales
FROM coffeeshop
WHERE transaction_date = '2023-05-18';

-- 2.2 Same day, shown rounded in thousands (e.g. 1.2K) for dashboard cards
SELECT
    CONCAT(ROUND(COUNT(transaction_id) / 1000, 1), 'K')                    AS total_orders,
    CONCAT(ROUND(SUM(transaction_qty) / 1000, 1), 'K')                     AS total_quantity,
    CONCAT(ROUND(SUM(unit_price * transaction_qty) / 1000, 1), 'K')        AS total_sales
FROM coffeeshop
WHERE transaction_date = '2023-05-18';

-- 2.3 Weekday vs weekend sales (example: February 2023)
-- DAYOFWEEK(): 1 = Sunday, 7 = Saturday
SELECT
    CASE WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekends'
         ELSE 'Weekdays'
    END AS day_type,
    CONCAT(ROUND(SUM(unit_price * transaction_qty) / 1000, 1), 'K') AS total_sales
FROM coffeeshop
WHERE MONTH(transaction_date) = 2
GROUP BY CASE WHEN DAYOFWEEK(transaction_date) IN (1, 7) THEN 'Weekends'
              ELSE 'Weekdays'
         END;

-- 2.4 Sales by store location (example: February 2023)
SELECT
    store_location,
    CONCAT(ROUND(SUM(unit_price * transaction_qty) / 1000, 2), 'K') AS total_sales
FROM coffeeshop
WHERE MONTH(transaction_date) = 2
GROUP BY store_location
ORDER BY SUM(unit_price * transaction_qty) DESC;

-- 2.5 Daily sales vs the month's average daily sales (February 2023)
-- Labels each day 'Above Average', 'Below Average' or 'Average'
SELECT
    day_of_month,
    CASE
        WHEN total_sales > avg_sales THEN 'Above Average'
        WHEN total_sales < avg_sales THEN 'Below Average'
        ELSE 'Average'
    END AS sales_status,
    total_sales
FROM (
    SELECT
        DAY(transaction_date) AS day_of_month,
        ROUND(SUM(unit_price * transaction_qty), 3) AS total_sales,
        AVG(SUM(unit_price * transaction_qty)) OVER () AS avg_sales
    FROM coffeeshop
    WHERE MONTH(transaction_date) = 2
    GROUP BY DAY(transaction_date)
) AS sales_data
ORDER BY day_of_month;

-- 2.6 Sales by product category (May 2023)
SELECT
    product_category,
    SUM(unit_price * transaction_qty) AS total_sales
FROM coffeeshop
WHERE MONTH(transaction_date) = 5
GROUP BY product_category
ORDER BY SUM(unit_price * transaction_qty) DESC;

-- 2.7 Top 10 product types by sales (May 2023)
-- To limit to one category add:  AND product_category = 'Coffee'
SELECT
    product_type,
    SUM(unit_price * transaction_qty) AS total_sales
FROM coffeeshop
WHERE MONTH(transaction_date) = 5
GROUP BY product_type
ORDER BY SUM(unit_price * transaction_qty) DESC
LIMIT 10;

-- 2.8 Sales by day of week (May 2023): total sales per weekday
SELECT
    CASE DAYOFWEEK(transaction_date)
        WHEN 2 THEN 'Monday'
        WHEN 3 THEN 'Tuesday'
        WHEN 4 THEN 'Wednesday'
        WHEN 5 THEN 'Thursday'
        WHEN 6 THEN 'Friday'
        WHEN 7 THEN 'Saturday'
        ELSE 'Sunday'
    END AS day_of_week,
    ROUND(SUM(unit_price * transaction_qty)) AS total_sales
FROM coffeeshop
WHERE MONTH(transaction_date) = 5
GROUP BY DAYOFWEEK(transaction_date)
ORDER BY MIN(WEEKDAY(transaction_date));


-- =====================================================================
-- 3. ADDED AFTER REVIEW: compare AVERAGES, not only totals
-- June 2023 had 5 Thursdays and 5 Fridays but only 4 of every other
-- weekday, so total sales per weekday are not a fair comparison.
-- Dividing by the number of days gives the average sales per day.
-- =====================================================================

-- 3.1 Average sales per weekday (June 2023)
SELECT
    DAYNAME(transaction_date)                           AS day_of_week,
    COUNT(DISTINCT transaction_date)                    AS days_in_month,
    ROUND(SUM(unit_price * transaction_qty))            AS total_sales,
    ROUND(SUM(unit_price * transaction_qty)
          / COUNT(DISTINCT transaction_date))           AS avg_sales_per_day
FROM coffeeshop
WHERE transaction_date >= '2023-06-01'
  AND transaction_date <  '2023-07-01'
GROUP BY DAYNAME(transaction_date), WEEKDAY(transaction_date)
ORDER BY WEEKDAY(transaction_date);
