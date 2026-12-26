-- =====================================================================
-- Sanity checks after loading the CSV files
-- Purpose : Confirm row count, event types and date range.
-- Result  : 20,692,840 rows; 4 event types; Oct 2019 - Feb 2020 (UTC)
-- =====================================================================

SELECT COUNT(*) AS total_rows FROM raw_events;

SELECT event_type, COUNT(*) AS total
FROM raw_events
GROUP BY event_type
ORDER BY total DESC;

SELECT MIN(event_time) AS first_event,
       MAX(event_time) AS last_event
FROM raw_events;