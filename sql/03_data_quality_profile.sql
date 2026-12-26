-- =====================================================================
-- Data quality profile of raw_events
-- Purpose : Measure missing values, invalid prices and duplicates
--           before deciding on cleaning rules.
-- =====================================================================

-- 1) Missing and invalid values
SELECT
    COUNT(*)                                       AS total_rows,
    COUNT(*) FILTER (WHERE brand IS NULL)          AS missing_brand,
    COUNT(*) FILTER (WHERE category_code IS NULL)  AS missing_category_code,
    COUNT(*) FILTER (WHERE price IS NULL)          AS missing_price,
    COUNT(*) FILTER (WHERE price <= 0)             AS zero_or_negative_price,
    COUNT(*) FILTER (WHERE user_session IS NULL)   AS missing_session
FROM raw_events;

-- 2) Which event types carry zero or negative prices
SELECT event_type, COUNT(*) AS rows_with_bad_price
FROM raw_events
WHERE price <= 0
GROUP BY event_type
ORDER BY rows_with_bad_price DESC;

-- 3) Number of exact-duplicate groups (rows that appear 2+ times)
SELECT COUNT(*) AS duplicate_groups
FROM (
    SELECT 1
    FROM raw_events
    GROUP BY event_time, event_type, product_id, category_id,
             category_code, brand, price, user_id, user_session
    HAVING COUNT(*) > 1
) AS dup_groups;