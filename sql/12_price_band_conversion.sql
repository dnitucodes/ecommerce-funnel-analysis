-- =====================================================================
-- Conversion by price band (view -> purchase)
-- Unit    : distinct (session, product) pairs
-- Filter  : valid_price = TRUE
-- =====================================================================

WITH product_sessions AS (
    SELECT
        user_session,
        product_id,
        MAX(price) AS price,
        MAX(CASE WHEN event_type = 'view'     THEN 1 ELSE 0 END) AS viewed,
        MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS purchased
    FROM clean_events
    WHERE valid_price = TRUE
    GROUP BY user_session, product_id
),
banded AS (
    SELECT
        CASE
            WHEN price < 2   THEN '1) under 2'
            WHEN price < 5   THEN '2) 2 to 5'
            WHEN price < 10  THEN '3) 5 to 10'
            WHEN price < 25  THEN '4) 10 to 25'
            WHEN price < 100 THEN '5) 25 to 100'
            ELSE                  '6) 100 and above'
        END AS price_band,
        viewed,
        purchased
    FROM product_sessions
)
SELECT
    price_band,
    SUM(viewed)                                                    AS viewed_products,
    SUM(CASE WHEN viewed = 1 AND purchased = 1 THEN 1 ELSE 0 END)  AS purchased_products,
    ROUND(100.0 * SUM(CASE WHEN viewed = 1 AND purchased = 1 THEN 1 ELSE 0 END)
          / NULLIF(SUM(viewed), 0), 2)                             AS view_to_purchase_pct
FROM banded
GROUP BY price_band
ORDER BY price_band;