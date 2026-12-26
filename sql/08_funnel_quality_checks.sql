-- =====================================================================
-- Funnel quality checks
-- Purpose : Measure how many sessions skip a funnel stage
--           (e.g. purchase without a logged view or cart).
-- =====================================================================

WITH session_flags AS (
    SELECT
        user_session,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'cart'     THEN 1 ELSE 0 END) AS carted,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    GROUP BY user_session
)
SELECT
    COUNT(*) FILTER (WHERE carted = 1 AND viewed = 0)                   AS cart_without_view,
    COUNT(*) FILTER (WHERE purchased = 1 AND carted = 0)                AS purchase_without_cart,
    COUNT(*) FILTER (WHERE purchased = 1 AND viewed = 0)                AS purchase_without_view,
    COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1) AS strict_funnel_purchase
FROM session_flags;