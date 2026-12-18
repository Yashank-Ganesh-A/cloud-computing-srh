# Migration plan

Launch customer: SHP01 - Alpine Outdoor.

From today's platform to Version 2 without losing data.

## Phases

| Phase | What changes | What keeps running meanwhile | How you know it worked | How you'd undo it |
|---|---|---|---|---|
| 1. Preparation | Create separate development and production environments, remote Terraform state, tenant registry and access policies. | Existing ingestion, storage and dashboards. | CI/CD checks pass and tenant isolation tests succeed. | Revert infrastructure changes through Git and Terraform. |
| 2. Parallel processing | Introduce shared Pub/Sub and Cloud Run, tenant-specific archives and BigQuery datasets. Replay eligible historical data and run both V1 and V2 for seven days. | Deployed Alpine V1 Pub/Sub, five-minute Cloud Run jobs, GCS and BigQuery (enable only for the approved test/overlap). | Compare event IDs, shipment counts, costs and carrier reliability results. | Keep the old pipeline as the primary system and replay missing events. |
| 3. Controlled migration | Move customers gradually to Version 2. Introduce rail ingestion and regional recovery. | Old platform remains available during validation. | Verify freshness, access controls, data completeness and recovery targets. | Route customers back to the old platform and reconcile new events. |
| 4. Final transition | Retire V1 only after V2 passes acceptance gates; keep unused legacy compute stopped. Introduce API and benchmark functionality after validation. | Version 2 processing, dashboards and monitoring. | Confirm stable operations, privacy controls and acceptable monthly costs. | Restore the previous deployment through CI/CD and replay eligible archived events. |

## The data

- **What moves, and how:** Rebuild historical shipment
  records from the raw archive. Replay available events
  and migrate bookings, rates and schedules into
  tenant-specific BigQuery datasets.

- **How you check nothing was lost:** Compare distinct
  event IDs, shipment IDs, booking costs and carrier
  reliability results between old and new platforms.
  Investigate missing records and duplicates before
  switching production traffic.

- **What you delete, and when:** Remove redundant old
  infrastructure after successful migration. Delete all
  departing shipper data within 30 days, including
  archives, datasets, replicas, backups and cached
  results. Prevent deleted data from returning
  during replay or rollback.

## Customer onboarding

Automate dataset creation, archive access, tenant
registration and permissions through Terraform
and approved CI/CD workflows.

Proposed onboarding target: less than one hour,
including positive and negative access tests.

## Migration acceptance criteria

- No unexplained missing or duplicate events.
- No unauthorized cross-tenant access.
- Alpine freshness within 60 minutes.
- Reliability measured against 55% on every lane.
- Monthly availability target of 99.5%.
- Regional data loss limited to one hour.
- Proposed regional recovery time within two hours.
- Rail CSV processing within one hour of receipt.
- Monthly average cost within USD 15 per shipper.

## Budget clarification (professor update, 11 December 2026)

Alpine's current standalone platform cap increased from USD 20 to USD 40/month, but the **25-shipper redesign** remains capped at USD 375/month (USD 15 per shipper on average). The redesigned platform allocation in this migration plan remains the preliminary USD 275/month. Monthly budget compliance and migration overlap costs are not yet verified by GCP billing.

## Cost while you migrate

Plan seven days of parallel operation from the optimized, deployed V1 (USD 24/month allocation) to the proposed V2 (USD 275/month allocation), consistent with the final board presentation.

| Item | USD planning allocation |
|---|---:|
| V1 + V2, full-month equivalent | 299.00 |
| Seven days of both platforms | 69.77 |
| Additional seven days of V1 | 5.60 |
| Transition month: V2 + seven days of V1 | 280.60 |
| Transition headroom against USD 375 | 94.40 |

Calculation: (24 + 275) × 7/30 = 69.77; 275 + 24 × 7/30 = 280.60. Excludes historical backfill and any residual legacy charges; assumes V2 paid for a full month and V1 for seven days. The earlier USD 356.38 scenario used the legacy USD 348.75/month infrastructure subtotal and is not the selected V1-to-V2 scenario.

The riskiest gate is isolation and cutover: compare event IDs, counts, reliability and access permissions; block production if data is missing, duplicated or exposed. Restore V1 routing and replay eligible events if the gate fails, while respecting deletion records. Actual costs, RPO/RTO and sustained freshness require testing. No production migration has been performed.
