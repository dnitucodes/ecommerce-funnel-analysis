-- =====================================================================
-- Daily strict funnel for November 2019 (Black Friday = 29 Nov)
-- Unit    : user_session, assigned to the day of its first event (UTC)
-- =====================================================================

WITH session_flags AS (
    SELECT
        user_session,
        DATE_TRUNC('day', MIN(event_time AT TIME ZONE 'UTC'))::date AS session_day,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'cart'     THEN 1 ELSE 0 END) AS carted,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    GROUP BY user_session
)
SELECT
    session_day::text AS day,
    COUNT(*) FILTER (WHERE viewed = 1) AS step1_view,
    COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1) AS purchases,
    ROUND(100.0 * COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1)
          / NULLIF(COUNT(*) FILTER (WHERE viewed = 1), 0), 2) AS conversion_pct
FROM session_flags
WHERE session_day >= '2019-11-01' AND session_day < '2019-12-01'
GROUP BY session_day
ORDER BY session_day;