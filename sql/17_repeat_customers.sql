-- =====================================================================
-- Repeat vs one-time buyers
-- Unit    : user_id, counting distinct purchasing sessions
-- Filter  : valid_price = TRUE
-- Note    : "Repeat" = purchases in more than one session within the
--           5-month window only.
-- =====================================================================

WITH buyer_summary AS (
    SELECT
        user_id,
        COUNT(DISTINCT user_session) AS purchase_sessions,
        SUM(price)                   AS revenue
    FROM (
        SELECT DISTINCT user_id, user_session, product_id, price
        FROM clean_events
        WHERE event_type = 'purchase' AND valid_price = TRUE
    ) p
    GROUP BY user_id
)
SELECT
    CASE WHEN purchase_sessions = 1 THEN '1) one-time buyer'
         WHEN purchase_sessions = 2 THEN '2) two purchases'
         WHEN purchase_sessions BETWEEN 3 AND 5 THEN '3) 3 to 5 purchases'
         ELSE '4) 6 or more purchases'
    END                    AS buyer_type,
    COUNT(*)               AS buyers,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(revenue), 2) AS avg_revenue_per_buyer
FROM buyer_summary
GROUP BY buyer_type
ORDER BY buyer_type;