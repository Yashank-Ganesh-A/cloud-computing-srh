# ADR 006: Shared scheduled microbatch processing

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirements 2 and 7: 25 shippers, four times V1 traffic, USD 375 total, Alpine one-hour freshness.

## Options considered
Keep always-on Kafka/Dataflow (legacy USD 348.75 subtotal leaves little budget); run shared Cloud Run Jobs every 30 minutes; use event-driven processing for tight-SLA tenants.

## Decision
Propose shared Pub/Sub, Cloud Run and BigQuery microbatches for Alpine; evaluate separate schedules for other tenants.

## Consequences
Cloud Run USD 40 and Pub/Sub USD 10/month planning allocations within USD 275 total. Capacity at 1,000/30 minutes is 33/min against 28/min assumed demand. At 10× V1, backlog grows; increase batch size, parallelism or frequency and recost. No SLA proof.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
