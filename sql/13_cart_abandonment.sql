-- =====================================================================
-- Cart abandonment and potential revenue left in abandoned carts
-- Definition : abandoned session = has a cart event, no purchase event
-- Note       : Upper bound, not realised loss. Prices are per item;
--              the dataset has no quantity column.
-- =====================================================================

WITH cart_products AS (
    SELECT user_session, product_id, MAX(price) AS price
    FROM clean_events
    WHERE event_type = 'cart' AND valid_price = TRUE
    GROUP BY user_session, product_id
),
session_status AS (
    SELECT
        user_session,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    GROUP BY user_session
)
SELECT
    COUNT(DISTINCT c.user_session)                                AS cart_sessions,
    COUNT(DISTINCT c.user_session) FILTER (WHERE s.purchased = 0) AS abandoned_sessions,
    ROUND(100.0 * COUNT(DISTINCT c.user_session) FILTER (WHERE s.purchased = 0)
          / COUNT(DISTINCT c.user_session), 2)                    AS abandonment_rate_pct,
    ROUND(SUM(c.price) FILTER (WHERE s.purchased = 0), 2)         AS potential_revenue_lost
FROM cart_products c
JOIN session_status s ON s.user_session = c.user_session;