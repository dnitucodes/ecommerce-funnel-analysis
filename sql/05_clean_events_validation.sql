-- =====================================================================
-- Validate clean_events
-- Expected: 19,579,657 rows; missing_session = 0
-- =====================================================================

SELECT
    COUNT(*)                                     AS total_rows,
    COUNT(*) FILTER (WHERE brand = 'unknown')    AS unknown_brand,
    COUNT(*) FILTER (WHERE valid_price = FALSE)  AS invalid_price,
    COUNT(*) FILTER (WHERE user_session IS NULL) AS missing_session
FROM clean_events;