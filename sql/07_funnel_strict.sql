-- =====================================================================
-- Strict session-level funnel: View -> Cart -> Purchase
-- Unit    : user_session
-- Purpose : Count only sessions that completed every earlier stage.
--           Returned as one row per stage for the funnel chart.
-- Note    : Checks that the events happened in the session, not their
--           time order.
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
SELECT '1) View' AS stage,
       COUNT(*) FILTER (WHERE viewed = 1) AS sessions
FROM session_flags
UNION ALL
SELECT '2) View + Cart',
       COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1)
FROM session_flags
UNION ALL
SELECT '3) View + Cart + Purchase',
       COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1)
FROM session_flags;