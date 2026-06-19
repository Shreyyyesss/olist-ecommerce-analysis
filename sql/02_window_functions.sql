-- =========================================================
-- 02_window_functions.sql
-- Top Customers by Revenue (window functions: RANK, ROW_NUMBER)
-- and top product category per state (CTE + PARTITION BY)
-- =========================================================

-- --- Top 10 Customers by Revenue ---
-- ROW_NUMBER is used over RANK here so ties don't return more than 10 rows.
SELECT
    c.customer_unique_id,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_spent,
    ROW_NUMBER() OVER (ORDER BY SUM(oi.price + oi.freight_value) DESC) AS rank_num
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id
ORDER BY rank_num
LIMIT 10;

-- --- Top Product Category per State ---
-- PARTITION BY resets the ranking within each state, so we get exactly
-- one "winning" category per state instead of one global top category.
WITH state_category_revenue AS (
    SELECT
        c.customer_state,
        p.product_category_name,
        SUM(oi.price + oi.freight_value) AS revenue,
        ROW_NUMBER() OVER (
            PARTITION BY c.customer_state
            ORDER BY SUM(oi.price + oi.freight_value) DESC
        ) AS rn
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN products p ON oi.product_id = p.product_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY c.customer_state, p.product_category_name
)
SELECT customer_state, product_category_name, ROUND(revenue, 2) AS revenue
FROM state_category_revenue
WHERE rn = 1
ORDER BY revenue DESC;
