# Session 06: Air Events through Pub/Sub

## 1. Webhook URL

https://project-e0e04765-c8ed-4a4b-854.ey.r.appspot.com/events

## 2. Webhook Validation

AIR request: HTTP 202 Accepted

OCEAN request: HTTP 400 Bad Request

Error response:
{"error":"Only AIR events are accepted. Ocean events belong on Kafka."}

## 3. BigQuery Results

BOOKED: 61
RECEIVED: 52
DEPARTED: 43
ARRIVED: 26
DELIVERED: 17
DELAYED: 2

Total messages: 201

## 4. Publishing Latency

Sample size: 20 events
Minimum delay: 45 ms
Maximum delay: 122 ms

## 5. Duplicate Event Analysis

Total messages: 401
Unique Pub/Sub message IDs: 401
Distinct event IDs: 377
Duplicate events: 24
Overall duplicate rate: 5.99%

Deduplication should use event_id rather than
Pub/Sub message_id.

## 6. Message Replay

The debug subscription was reset to
2026-12-02T15:41:10 UTC.

Five historical messages were retrieved and
successfully acknowledged after the seek operation.

Redelivery of specific previously acknowledged
messages was not independently confirmed.

## 7. Launch Customer Architecture Decision

Our launch customer is SHP01 Alpine Outdoor,
which currently uses ocean shipments only.

If the customer introduces air shipments,
I would recommend managed Pub/Sub because it
reduces infrastructure management compared
with self-managed Kafka.

Pub/Sub provides shipment-level ordering keys
and supports replay through message retention.

Usage-based pricing may be suitable for low-volume
air traffic, although actual costs must be measured
against the customer's revised current V1 budget of USD 40/month
(previously USD 20/month). The professor's budget is denominated
in USD; Google Cloud's billing currency may differ. The existing
Session 06 AIR-only webhook is workshop history, not Alpine's
proposed OCEAN-only Pub/Sub production pipeline.
