# Impact of the evolution brief

Launch customer: SHP01 - Alpine Outdoor

## Updated customer budget context (11 December 2026)

The professor raised Alpine's **single-customer current-platform** budget from USD 20 to USD 40/month. This does not increase the redesign cap: 25 shippers must share a USD 375/month platform (USD 15 per shipper average), with Alpine freshness relaxed from 15 to 60 minutes. Existing redesign choices and the preliminary USD 275 total allocation therefore remain unchanged pending cost and load testing.

## Requirement by requirement

| Requirement | What it touches in today's platform | Keep, change, add or remove | Priority |
|---|---|---|---|
| 1. From one shipper to 25 | BigQuery, Cloud Storage, ingestion pipelines and dashboards | Keep BigQuery and Cloud Storage. Add tenant isolation, shipper-specific archive prefixes, automated onboarding and deletion workflows. Scale processing for four times the current events. | Now |
| 2. Cost per shipper | GKE, Dataflow, BigQuery, Cloud Storage and billing | Replace dedicated always-running infrastructure with shared serverless processing. Add cost allocation and per-shipper usage tracking. | Now |
| 3. Staying up | Single-zone GKE, ingestion pipelines and raw archive | Replace single-zone dependencies with managed regional services. Add cross-region recovery, monitoring and recovery testing. Target 99.5% availability and an RPO of one hour or less. | Now |
| 4. A bigger team | Terraform, GitHub Actions and Cloud Monitoring | Add separate development and production environments, remote Terraform state, automated deployments, approval controls and on-call runbooks. | Now |
| 5. An API for shippers | BigQuery, live_status and carrier reliability tables | Add an authenticated Cloud Run API with tenant-level authorization, request quotas and cached results. | Later - after tenant isolation is validated |
| 6. A market benchmark | BigQuery bookings, schedules and carrier reliability data | Add daily aggregated benchmark tables. Suppress results involving fewer than five distinct shippers and apply additional privacy checks. | Later - after privacy validation |
| 7. Alpine: lower cost and relaxed freshness | Kafka, GKE, Dataflow and processing schedules | Reduce the budget to USD 15 per shipper. Replace always-running processing with scheduled serverless processing every 30 minutes. Accept slower shipment updates within the one-hour target. | Now |
| 8. Alpine: rail transportation | Cloud Storage, ingestion pipelines, bookings and schedules | Add weekly SFTP CSV ingestion, file validation, duplicate detection and support for rail lanes CNCKG-DEDUI and CNWUH-DEHAM. | Now |

## Where the requirements pull against each other

- Data deletion versus historical replay: The raw archive supports recovery and replay, but every departing shipper's data must be deleted within 30 days. Use shipper-specific storage paths, deletion tracking and controlled backup retention. Prevent deleted data from returning during replay.

- Availability versus budget: Multi-region infrastructure improves availability but increases cost. Prefer shared managed services and cross-region recovery instead of maintaining two expensive active clusters.

- Rail freshness versus weekly delivery: Rail operators send CSV files only on Mondays. Measure platform processing freshness from file receipt, display the source timestamp and explain that real-time rail tracking is unavailable.

- Market benchmarks versus tenant privacy: Small groups can reveal another shipper's performance. Suppress small cohorts and assess inference risks before publishing benchmarks.

## Assumptions and questions

- The platform serves 25 shippers with four times today's event volume.
- The total monthly budget is USD 375, averaging USD 15 per shipper.
- Alpine's existing reliability target remains 55 percent on every lane.
- The proposed minimum benchmark cohort is five distinct shippers. This threshold alone does not guarantee privacy.
- The proposed regional recovery time objective is two hours or less, subject to the overall monthly availability requirement.
- Confirm rail CSV schemas, SFTP credentials, delivery times and whether the operators support file resubmission.
- Confirm backup retention and deletion obligations with the company.
- Confirm API traffic limits and expected request volumes.
- Cost, availability, recovery and freshness targets must be validated before production deployment.
