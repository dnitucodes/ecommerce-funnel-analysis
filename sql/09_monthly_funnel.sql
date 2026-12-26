-- =====================================================================
-- Monthly strict funnel
-- Unit    : user_session, assigned to the month of its first event (UTC)
-- Purpose : Compare conversion across months (Oct 2019 - Feb 2020)
-- =====================================================================

WITH session_flags AS (
    SELECT
        user_session,
        DATE_TRUNC('month', MIN(event_time AT TIME ZONE 'UTC')) AS session_month,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'cart'     THEN 1 ELSE 0 END) AS carted,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    GROUP BY user_session
)
SELECT
    TO_CHAR(session_month, 'YYYY-MM')                                         AS month,
    COUNT(*) FILTER (WHERE viewed = 1)                                        AS step1_view,
    COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1)                         AS step2_view_cart,
    COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1)       AS step3_view_cart_purchase,
    ROUND(100.0 * COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1)
          / NULLIF(COUNT(*) FILTER (WHERE viewed = 1), 0), 2)                 AS view_to_cart_pct,
    ROUND(100.0 * COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1)
          / NULLIF(COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1), 0), 2)  AS cart_to_purchase_pct
FROM session_flags
GROUP BY session_month
ORDER BY session_month;