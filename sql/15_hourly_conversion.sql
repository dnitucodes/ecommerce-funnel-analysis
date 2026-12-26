-- =====================================================================
-- Strict funnel conversion by hour of day (UTC)
-- Unit    : user_session, assigned to the hour of its first event
-- =====================================================================

WITH session_flags AS (
    SELECT
        user_session,
        EXTRACT(HOUR FROM MIN(event_time AT TIME ZONE 'UTC'))::int AS hour_utc,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'cart'     THEN 1 ELSE 0 END) AS carted,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    GROUP BY user_session
)
SELECT
    hour_utc,
    COUNT(*) FILTER (WHERE viewed = 1)                                  AS step1_view,
    COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1) AS purchases,
    ROUND(100.0 * COUNT(*) FILTER (WHERE viewed = 1 AND carted = 1 AND purchased = 1)
          / NULLIF(COUNT(*) FILTER (WHERE viewed = 1), 0), 2)           AS conversion_pct
FROM session_flags
GROUP BY hour_utc
ORDER BY hour_utc;