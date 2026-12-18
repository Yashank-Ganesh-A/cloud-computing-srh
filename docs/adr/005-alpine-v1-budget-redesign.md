# ADR 005: Alpine Outdoor V1 budget-constrained production candidate

**Status:** Deployed and manually tested; production acceptance pending (updated 18 December 2026). **Date:** 2026-12-11. **Scope:** SHP01 ocean-only original requirements.

## Context

Alpine Outdoor requires updates within 15 minutes, at least 55% on-time arrivals within the agreed 24-hour grace period on *each* of four lanes and under **USD 40 monthly cloud spend** (revised 11 December 2026; formerly USD 20). Legacy GKE/Kafka + continuously running Dataflow cost subtotal is USD 348.75 monthly (other costs excluded). Historical lane KPI: 2 of 4 pass, 2 fail. These failures are carrier outcomes that architecture alone cannot repair.

## Decision

Use Pub/Sub plus a 5-minute scheduled Cloud Run Job to archive JSONL into Cloud Storage and append normalized batches via BigQuery load jobs. A view deduplicates replayed event IDs. Keep original educational infrastructure, SQL and the separately documented multi-tenant V2 architecture untouched in Git. Scheduler starts **paused** until measurements establish costs, security and end-to-end freshness.

## Tradeoffs

- Lower fixed infrastructure overhead, but BigQuery load latency plus at-least-once message processing requires instrumentation.
- Scheduled batches can breach the 15-minute freshness objective under load or failure. Current 1,000 messages/5-minute cap is a bottleneck above ~200 messages/minute.
- The revised USD 24.00 planning allocation (updated to account for Cloud Run Jobs' 60-second minimum billable execution) is a **hypothesis**, not verified actual cost or current SKU quote; historical baseline is an incomplete subtotal.
- Store raw data for 30 days, staging for 2 days; lifecycle and retention must meet legal/operational requirements.
- The event pipeline displays real-time milestones; historical on-time arrival is measured against bookings and schedules, not a DELAYED flag.
- Avoid GKE/Kafka/Dataflow *only after* safe migration and teardown of old billable resources. The GitHub PR itself changes no cloud resources.

## Alternatives considered

Continue Kafka/Dataflow (too expensive for the budget); continuously running Cloud Run worker (adds fixed runtime expense); use only daily BigQuery batch (may miss 15-minute freshness). If load testing shows that five-minute batch jobs cannot pass freshness, use a small event-driven serverless subscriber and re-evaluate cost rather than silently relaxing the SLA.

## Acceptance

Successful automated tests, Terraform validation/plan, dry-run deployment, p95 and worst-case freshness checks, DLQ/replay recovery, four-lane reporting, 30-day spend with credits excluded and removal of unused legacy cloud resources. Deployment, six unit tests and the four-lane manual freshness check passed on 14 December. Sustained and peak-load freshness, DLQ/replay recovery, cost validation and decommissioning still require verification. See [test results](../../alpine-v1/test-results.md).
