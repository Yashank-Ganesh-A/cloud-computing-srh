# ADR 004: Multi-Tenant Data Isolation

## Status
Proposed

Date: 2026-12-10

## Context

Launch customer: SHP01 - Alpine Outdoor.

The platform must grow from one shipper to 25,
with four times the current event volume.

Each shipper must access only its own data.
Departing shippers' data must be deleted within 30 days.

The monthly budget is USD 15 per shipper,
or USD 375 across all 25 shippers.

Freshness is now 60 minutes, and the reliability
target remains 55% on every lane.

## Options considered

1. **Shared BigQuery tables:** Use shipper_id filters
   and row-level security. Easier shared analytics,
   but isolation and deletion require careful controls.

2. **Separate datasets per shipper:** Use dedicated
   BigQuery datasets and shipper-specific archive paths,
   while sharing ingestion and processing services.

3. **Separate cloud project per shipper:** Stronger
   infrastructure isolation, but greater operational
   complexity and management overhead.

## Decision

We chose **Option 2**, because separate datasets
provide clearer access boundaries and simplify
customer-specific deletion.

Shared Pub/Sub and Cloud Run processing reduce
duplicated infrastructure costs.

A tenant registry and automated Terraform workflows
will support routine customer onboarding.

## Consequences

- **Cost:** Shared processing avoids 25 dedicated
  pipelines. The target is USD 15 per shipper monthly.
  The actual estimate will be calculated separately.

- **Freshness:** Scheduled processing every 30 minutes,
  with the remaining time reserved for processing
  and publishing within the 60-minute target.

- **Complexity:** Manage dataset permissions,
  tenant routing, onboarding, deletion and recovery.
  Test authorization before exposing customer APIs.

- **What gets harder:** Cross-shipper benchmarks,
  schema updates across datasets and deletion from
  replicas and backups require additional automation.
