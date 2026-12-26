-- =====================================================================
-- Actual revenue from purchases
-- Unit    : distinct (session, product) purchased; valid_price = TRUE
-- Purpose : Benchmark for revenue left in abandoned carts.
-- =====================================================================

WITH purchased_products AS (
    SELECT user_session, product_id, MAX(price) AS price
    FROM clean_events
    WHERE event_type = 'purchase' AND valid_price = TRUE
    GROUP BY user_session, product_id
)
SELECT
    COUNT(DISTINCT user_session) AS purchasing_sessions,
    COUNT(*)                     AS purchased_items,
    ROUND(SUM(price), 2)         AS actual_revenue
FROM purchased_products;