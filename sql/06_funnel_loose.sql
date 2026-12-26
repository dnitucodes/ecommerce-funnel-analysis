-- =====================================================================
-- Loose session-level funnel: View, Cart, Purchase
-- Unit    : user_session
-- Note    : Each stage is counted independently, so a session can be
--           counted at Purchase without a View. This overstates
--           conversion; see 07_funnel_strict.sql for the strict version.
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
    COUNT(*)       AS total_sessions,
    SUM(viewed)    AS sessions_view,
    SUM(carted)    AS sessions_cart,
    SUM(purchased) AS sessions_purchase
FROM session_flags;