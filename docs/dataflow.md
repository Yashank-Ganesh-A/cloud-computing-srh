# Session 07 - Speed Layer on Dataflow

## Pipeline Architecture

The Apache Beam pipeline runs on Google Cloud Dataflow.
OCEAN events arrive through Kafka on GKE, while AIR
events arrive through Pub/Sub via the App Engine webhook.

The pipeline archives raw messages in Cloud Storage
using five-minute windows. It validates incoming events,
filters invalid records, removes duplicates using event_id,
and extracts the original event timestamp.

Valid events are written to freight.live_events.
The freight.live_status view displays the latest status
of each shipment. Departure events are aggregated by
port in five-minute windows and stored in
freight.departures_by_port.

## Testing and Results

- All 13 Python unit tests passed.
- Local pipeline produced 383 valid unique events.
- OCEAN events recorded: 122,466.
- AIR events recorded: 300.
- Overall measured freshness: 3 seconds.
- Latest inspected departure window: 78 departures.
- Raw JSONL archive files verified in Cloud Storage.
- Dataflow freshness: 10.15 and 0.62 minutes
  for the two inspected stages.
- Observed system latency: approximately 1 second.

## Launch Customer: SHP01 - Alpine Outdoor

The customer uses OCEAN shipments and requires
data freshness within 15 minutes (900 seconds).

The customer-specific BigQuery query returned
24,952 events with a freshness of 2 seconds.
The measured freshness therefore meets the customer
requirement at the time of testing.

## Data Freshness vs System Latency

Data freshness is conceptually closer to seconds_behind
because both describe the recency of event data.
However, Dataflow freshness considers pending older
events, while the SQL query measures the newest stored
event. System latency measures processing time inside
the pipeline.

## Proposed Customer-Specific Improvement

I would implement a freshness monitoring alert for
SHP01 OCEAN shipments whenever seconds_behind exceeds
900 seconds. This would help detect stale shipment data
and support the customer's freshness requirement.

The proposed alert has not yet been implemented.
