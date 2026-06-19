-- =========================================================
-- 03_cohort_repeat_purchase.sql
-- CTEs for cohort analysis and Repeat Purchase Rate KPI
-- =========================================================

-- --- Repeat Purchase Rate ---
-- Grouped by customer_unique_id (not customer_id) since Olist issues a
-- new customer_id per order but keeps customer_unique_id stable per person.
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_id
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
order_counts AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS num_orders
    FROM customer_orders
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN num_orders > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    ROUND(
        100.0 * SUM(CASE WHEN num_orders > 1 THEN 1 ELSE 0 END) / COUNT(*), 2
    ) AS repeat_purchase_rate_pct
FROM order_counts;

-- --- Monthly Cohort Sizes (new customers acquired per month) ---
WITH customer_orders AS (
    SELECT
        c.customer_unique_id,
        o.order_purchase_timestamp
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
),
first_purchase AS (
    SELECT
        customer_unique_id,
        MIN(order_purchase_timestamp) AS first_purchase_date
    FROM customer_orders
    GROUP BY customer_unique_id
)
SELECT
    strftime('%Y-%m', first_purchase_date) AS cohort_month,
    COUNT(*) AS new_customers
FROM first_purchase
GROUP BY cohort_month
ORDER BY cohort_month;
