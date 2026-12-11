-- Substitute PROJECT_ID and leave valid BigQuery identifiers in place.
-- Query-visible freshness of processed events (not carrier event age).
SELECT
  COUNT(*) AS events_last_24h,
  APPROX_QUANTILES(TIMESTAMP_DIFF(ingested_at, published_at, SECOND), 100)[OFFSET(95)] AS p95_ingestion_lag_seconds,
  MAX(TIMESTAMP_DIFF(ingested_at, published_at, SECOND)) AS max_ingestion_lag_seconds,
  MAX(ingested_at) AS latest_ingestion
FROM `PROJECT_ID.alpine_v1.events_deduplicated`
WHERE published_at >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 24 HOUR);

-- Count events per 5-minute published time bucket to detect overload.
SELECT
  TIMESTAMP_SECONDS(DIV(UNIX_SECONDS(published_at), 300) * 300) AS published_window,
  COUNT(*) AS event_count
FROM `PROJECT_ID.alpine_v1.events_deduplicated`
WHERE published_at >= TIMESTAMP_SUB(CURRENT_TIMESTAMP(), INTERVAL 1 DAY)
GROUP BY 1
ORDER BY 1 DESC;

-- The operational reliability metric is calculated from bookings and schedules.
-- Reuse the verified historical source of truth:
-- docs/metrics.md and the SQL in docs/reliability.sql (note: event DELAYED is
-- not the same as actual arrival > planned arrival + 24 hours).
