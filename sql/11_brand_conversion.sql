-- =====================================================================
-- Brand-level conversion (view -> purchase)
-- Unit    : distinct sessions per brand
-- Filter  : known brands only; brands with >= 5,000 viewing sessions
-- =====================================================================

WITH brand_sessions AS (
    SELECT
        brand,
        user_session,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    WHERE brand <> 'unknown'
    GROUP BY brand, user_session
)
SELECT
    brand,
    SUM(viewed)                                                    AS viewing_sessions,
    SUM(CASE WHEN viewed = 1 AND purchased = 1 THEN 1 ELSE 0 END)  AS purchasing_sessions,
    ROUND(100.0 * SUM(CASE WHEN viewed = 1 AND purchased = 1 THEN 1 ELSE 0 END)
          / NULLIF(SUM(viewed), 0), 2)                             AS view_to_purchase_pct
FROM brand_sessions
GROUP BY brand
HAVING SUM(viewed) >= 5000
ORDER BY view_to_purchase_pct DESC;