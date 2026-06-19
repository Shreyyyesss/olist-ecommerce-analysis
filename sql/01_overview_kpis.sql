-- =========================================================
-- 01_overview_kpis.sql
-- Core KPIs from Section 2 of the business requirements:
-- Total Revenue, Total Orders, Unique Customers, Avg Order
-- Value, Revenue by Region, Monthly/Quarterly Revenue & Orders
-- =========================================================

-- Excluding canceled/unavailable orders throughout, since those
-- represent no completed transaction and shouldn't count toward revenue.

-- --- Total Revenue ---
SELECT
    ROUND(SUM(oi.price + oi.freight_value), 2) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');

-- --- Total Orders ---
SELECT
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
WHERE o.order_status NOT IN ('canceled', 'unavailable');

-- --- Unique Customers ---
-- Uses customer_unique_id, not customer_id, since Olist assigns a new
-- customer_id per order but keeps customer_unique_id stable per person.
SELECT
    COUNT(DISTINCT c.customer_unique_id) AS unique_customers
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable');

-- --- Average Order Value ---
-- Revenue per item summed to the order level first, then averaged,
-- so an order with 3 items counts once, not three times.
WITH order_totals AS (
    SELECT
        o.order_id,
        SUM(oi.price + oi.freight_value) AS order_value
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY o.order_id
)
SELECT ROUND(AVG(order_value), 2) AS avg_order_value
FROM order_totals;

-- --- Revenue by Region (state) ---
SELECT
    c.customer_state,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_state
ORDER BY revenue DESC;

-- --- Monthly Revenue & Orders ---
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS month,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY month
ORDER BY month;

-- --- Quarterly Revenue & Orders ---
-- SQLite has no built-in quarter function, so we derive it from the month:
-- months 1-3 -> Q1, 4-6 -> Q2, 7-9 -> Q3, 10-12 -> Q4.
SELECT
    strftime('%Y', o.order_purchase_timestamp) || '-Q' ||
        ((CAST(strftime('%m', o.order_purchase_timestamp) AS INTEGER) - 1) / 3 + 1) AS quarter,
    ROUND(SUM(oi.price + oi.freight_value), 2) AS revenue,
    COUNT(DISTINCT o.order_id) AS orders
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY quarter
ORDER BY quarter;

-- --- Product Category Filter (example: revenue for one category) ---
-- Swap 'informatica_acessorios' for any category name to filter the
-- overview KPIs by product category, matching the "Added Filter for
-- Product Category" requirement.
SELECT
    ROUND(SUM(oi.price + oi.freight_value), 2) AS category_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
JOIN products p ON oi.product_id = p.product_id
WHERE o.order_status NOT IN ('canceled', 'unavailable')
  AND p.product_category_name = 'informatica_acessorios';
