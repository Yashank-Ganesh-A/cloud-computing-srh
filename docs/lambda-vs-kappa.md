# Session 8: One Table, Two Ways

## Objective

Compare Lambda and Kappa architectures by calculating
daily ocean carrier reliability using the same SQL query.

## Experiment Results

The raw archive contained 131,838 messages:
- Ocean events: 131,538
- Air events: 300

The Spark exploration job took 31 minutes and 10 seconds.
The Spark batch job took 41 minutes and 44 seconds.

Kafka replay reached zero consumer lag across all three
partitions. BigQuery contained 130,144 replayed events
during the draining process.

## Architecture Comparison

| Criteria | Lambda | Kappa |
|---|---|---|
| Data source | Cloud Storage archive | Kafka log |
| Processing | Spark on Dataproc | Dataflow and BigQuery |
| Time | 41m 44s batch execution | 3h 56m job lifetime, including idle time and draining |
| Cost | Dataproc VM and storage | Dataflow workers, Kafka and BigQuery |
| Maintenance | Separate batch and streaming pipelines | Reuses the streaming pipeline |
| Result rows | 13 | 12 |
| Matching rows | 12 | 12 |

Exact processing costs were not measured.
The replay completion time was not observed directly
because the job continued running during a break.

## Carrier Reliability Results

Results for December 3, 2026:

| Carrier | Arrived | Delayed | Lambda | Kappa |
|---|---:|---:|---:|---:|
| ATL | 1778 | 1470 | 17.3% | 17.3% |
| BLC | 1717 | 1141 | 33.5% | 33.5% |
| HRZ | 1813 | 0 | 100% | 100% |
| KST | 1741 | 708 | 59.3% | 59.3% |
| NWL | 1749 | 355 | 79.7% | 79.7% |
| ORS | 1717 | 891 | 48.1% | 48.1% |

All 12 named carrier and date combinations matched.
Overall, 12 of 13 comparison rows matched (92.31%).

## Schema Compatibility

The Lambda result contained one additional NULL group:
- Arrived shipments: 162
- Delayed shipments: 72
- On-time share: 55.6%

Schema V2 renames event_time to occurred_at and carrier
to carrier_code. Spark reads the raw archive, but the
SQL query uses the original field names.

Dataflow rejects events missing required fields such as
event_time. It also rejects unknown event types such as
CUSTOMS_HOLD and performs event deduplication.

These differences explain the likely cause of the mismatch.
The exact number of rejected V2 events was not measured.

A future improvement is to normalize both schema versions
before applying validation and reliability calculations.

## Spark Execution Plan

The Spark execution plan contained Exchange operations,
which redistribute data between partitions for aggregation
and joins. A broadcast hash join was also present.

## Recommendation for SHP01 - Alpine Outdoor

I recommend Kappa architecture for the launch customer
because it requires ocean shipment monitoring with a
15-minute freshness target and a revised USD 40 monthly budget (previously USD 20).

In the historical workshop, reusing one streaming pipeline reduced
maintenance and enabled replay from Kafka. The proposed low-cost
production alternative instead uses Pub/Sub, Cloud Run Jobs,
Cloud Storage and BigQuery; no dedicated Kafka/GKE or continuous
Dataflow billing is required once legacy resources are decommissioned.
The current USD 24.00/month allocation is preliminary, not a paid bill.

However, schema compatibility must be improved, and actual
cloud costs must be measured before confirming that the
monthly budget can be met.

The raw Cloud Storage archive should be retained for
historical recovery and auditing.

## Conclusion

Both architectures produced identical reliability results
for all valid carrier and date combinations. The additional
NULL group demonstrates the importance of consistent schema
handling and validation across processing systems.
