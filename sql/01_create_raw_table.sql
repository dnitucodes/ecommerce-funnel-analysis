-- =====================================================================
-- Create the raw events table
-- Purpose : Store the 5 monthly CSV files exactly as received.
-- Note    : This table is never modified after loading.
-- =====================================================================



CREATE TABLE raw_events (
    event_time     TIMESTAMPTZ,
    event_type     TEXT,
    product_id     BIGINT,
    category_id    BIGINT,
    category_code  TEXT,
    brand          TEXT,
    price          NUMERIC(10,2),
    user_id        BIGINT,
    user_session   TEXT
);
