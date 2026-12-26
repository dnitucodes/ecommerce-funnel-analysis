-- =====================================================================
-- Build the cleaned table
-- Source  : raw_events (untouched)
-- Rules   : 1) remove exact duplicate rows
--           2) drop rows with no user_session
--           3) fill missing brand / category_code with 'unknown'
--           4) keep zero-price rows but flag them (valid_price)
-- Result  : 19,579,657 rows
-- =====================================================================

CREATE TABLE clean_events AS
SELECT DISTINCT
    event_time,
    event_type,
    product_id,
    category_id,
    COALESCE(category_code, 'unknown') AS category_code,
    COALESCE(brand, 'unknown')         AS brand,
    price,
    (price > 0)                        AS valid_price,
    user_id,
    user_session
FROM raw_events
WHERE user_session IS NOT NULL;

-- Indexes to speed up session-level queries (run one at a time)
CREATE INDEX idx_clean_session    ON clean_events (user_session);
CREATE INDEX idx_clean_event_type ON clean_events (event_type);