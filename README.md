# Cloud Computing and Data Architectures — SRH Hamburg, Winter 2026

Over five weeks you build a freight-analytics data platform on Google Cloud, layer by layer, then redesign it and defend it at an architecture board.

Sessions run 16:30–19:00 in seminar room 1.4.

## Start here
1. Read the [course overview](COURSE_OVERVIEW.md)
2. [Set up Google Cloud](setup/gcp.md)
3. [Set up Databricks Free Edition](setup/databricks.md)
4. Fork this repo in session 3: your fork holds your own project, and it's what you hand in.

## Schedule
| # | Date | Session |
|---|---|---|
| 01 | 2026-11-16 | [Cloud architecture and GCP fundamentals](sessions/01-cloud-architecture-and-gcp-fundamentals) |
| 02 | 2026-11-18 | [Storing data in the cloud](sessions/02-storing-data-in-the-cloud) |
| 03 | 2026-11-20 | [Batch, streams and architecture patterns](sessions/03-batch-streams-and-architecture-patterns) |
| 04 | 2026-11-23 | [Docker and Kubernetes on GKE](sessions/04-docker-and-kubernetes-on-gke) |
| 05 | 2026-11-25 | [Kafka on GKE](sessions/05-kafka-on-gke) |
| 06 | 2026-11-30 | [Pub/Sub and App Engine](sessions/06-pub-sub-and-app-engine) |
| 07 | 2026-12-02 | [Dataflow](sessions/07-dataflow) |
| 08 | 2026-12-03 | [Spark on Dataproc](sessions/08-spark-on-dataproc) |
| 09 | 2026-12-04 | [Databricks](sessions/09-databricks) |
| 10 | 2026-12-09 | [Production readiness and project lab](sessions/10-production-readiness-and-project-lab) |
| 11 | 2026-12-10 | [Evolution brief](sessions/11-evolution-brief) |
| 12 | 2026-12-11 | [Redesign lab](https://github.com/sham100768/cloud-computing-srh/tree/main/sessions/12-redesign-lab) |
| 13 | 2026-12-14 | [AI foundations and project lab](https://github.com/sham100768/cloud-computing-srh/tree/main/sessions/13-ai-foundations-and-project-lab) |
| 14 | 2026-12-16 | [Architecture board: shippers 1-3](https://github.com/sham100768/cloud-computing-srh/tree/main/sessions/14-architecture-board-shippers-1-3) |
| 15 | 2026-12-18 | [Architecture board: shippers 4-7](https://github.com/sham100768/cloud-computing-srh/tree/main/sessions/15-architecture-board-shippers-4-7) |

Sessions 12–15 link to the lecturer's updated course materials; the fork preserves the earlier session folders for historical reference.

## Repo layout
- `setup/` — account setup guides
- `sessions/` — one folder per session: slides, workshop, starter code, notes
- `project/` — brief, report template, marking criteria
- `architecture/` — reference architecture
- `event-generator/` — the shipment event generator used from session 2

---

# Freight Analytics Platform - Individual Project

Student: Yashank Akula
University: SRH Hamburg
Launch customer: Alpine Outdoor (SHP01)

## Customer requirements

**Latest professor update (11 December 2026):** The current single-customer budget is USD 40/month; for the 25-customer evolution redesign, the Alpine allocation remains USD 15 per shipper/month and the overall shared-platform cap is USD 375/month. The original USD 20 was the *previous* V1 limit, not the current one. The 15-minute V1 freshness and one-hour V2 freshness are separate targets.


- Transport mode: Ocean only.
- Freshness: Within 15 minutes.
- Reliability: At least 55% on time on every lane.
- Current-platform monthly budget (revised 11 December 2026): USD 40; the historical target was USD 20.

## Platform architecture

```mermaid
flowchart TD
    A[Event Generator] --> B[Kafka on GKE - Ocean]
    A --> C[Pub/Sub - Air]
    B --> D[Dataflow]
    C --> D
    D --> E[BigQuery]
    D --> F[Cloud Storage Archive]
    F --> G[Spark on Dataproc]
    G --> E
    F --> H[Databricks Lakehouse]
    E --> I[Shipment Analytics]
    J[Cloud Monitoring] --> K[Email Alerts]
    L[Cloud Billing] --> M[Budget Alerts]
    N[GitHub Actions] --> O[Terraform and Python Checks]
```

This diagram represents the workshop architecture,
not the separate, deployed and manually tested low-cost V1 implementation.

## Deployment order

1. Configure Google Cloud project and billing.
2. Provision Cloud Storage using Session 1.
3. Create BigQuery datasets and tables using Session 2.
4. Configure GKE and containers using Session 4.
5. Configure Kafka using Session 5.
6. Configure Pub/Sub using Session 6.
7. Deploy Dataflow using Session 7.
8. Run Spark batch and replay analysis using Session 8.
9. Explore Delta Lake and MLflow using Session 9.
10. Configure CI/CD, monitoring and budget alerts using Session 10.

Follow the corresponding workshop instructions for each stage.
Do not start compute resources unless required.

## Monitoring and production readiness

- Dashboard: Freight platform.
- Normal air-event alert threshold: 10 minutes.
- Temporary alert drill threshold: 3 minutes.
- Email notification successfully received.
- Alert incident successfully resolved.
- Current monthly budget alert: EUR 40, updated on 13 December 2026. Local Terraform configuration also uses 40.00. The previous alert was EUR 20.
- Budget notifications: 50%, 90% and forecast 100%.
- GitHub Actions: Terraform and Python checks passed.
- Pull request failure, correction and merge tested successfully.

Budget alerts are notifications, not automatic spending limits.
This is the workshop AIR monitoring dashboard, not a customer-facing Alpine dashboard. The four-lane Alpine V1 manual freshness test is documented below.

## Customer performance

- Total shipments analyzed: 156.
- On-time shipments: 91.
- Delayed shipments: 65.
- Overall reliability: 58.33%.
- Reliability target achieved on 2 of 4 lanes.
- Historical expenditure: EUR 10.87.
- Estimated monthly infrastructure subtotal: USD 348.75.
- Revised current-platform monthly budget: USD 40 (previously USD 20).
- Estimated budget excess against revised current-platform limit: USD 308.75 (subtotal excludes other charges).

## Current Alpine V1 and proposed V2

The lower-cost SHP01-only serverless implementation was deployed and manually tested on 14 December 2026. Pub/Sub, Cloud Run Jobs, GCS and BigQuery handle ocean events. The five-minute scheduler is paused. The four synthetic messages were query-visible in 26–29 seconds; sustained freshness and actual cost remain unverified. V2 is a separate proposal for 25 shippers, not a deployed system.

- [V1 architecture](docs/architecture/alpine-outdoor.md)
- [V2 architecture](docs/architecture/v2.md)
- [V1 test results](alpine-v1/test-results.md)
- [V2 migration plan](docs/redesign/migration-plan.md)

## Project documentation

Final report due **20 December 2026** according to the lecturer's [current report template](https://github.com/sham100768/cloud-computing-srh/blob/main/project/report-template.md). The board took place on 16 December (student confirmed no changes requested).

- [Final project report](docs/project-report.md)
- [Architecture Board presentation](docs/presentation/Alpine_Outdoor_Unique_Architectures.pptx) (16 December 2026; student confirmed presentation completed)
- [AI prompt and verification log](prompts/README.md)
- [Evolution impact and priorities](docs/redesign/impact.md)
- [V2 architecture decisions](docs/adr/)

- [Reliability metrics](docs/metrics.md)
- [Cost estimate](docs/cost-estimate.md)
- [ADR 001 - Processing architecture](docs/adr/001-processing-pattern.md)
- [ADR 002 - Messaging service](docs/adr/002-messaging-service.md)
- [ADR 003 - Analytics platform](docs/adr/003-analytics-platform.md)
- [Lambda vs Kappa analysis](docs/lambda-vs-kappa.md)
- [Databricks notebook](docs/freight-lakehouse.ipynb)
- [Week 3 report](docs/week-3.md)

## Teardown and cost control

- Stop active Dataflow jobs when processing is finished.
- Delete temporary Dataproc clusters.
- Scale GKE worker nodes to zero when not required.
- Check for unused Compute Engine instances.
- Retain required BigQuery tables and Cloud Storage archives.
- Retain monitoring policies, dashboard and budget alerts.
- Review billing regularly for remaining charges.

Do not delete project data required for assessment.

## Alpine Outdoor V1 cost-constrained production candidate (merged source)

**Revised estimate:** USD 24.00/month *planning allocation* under the USD 40/month V1 cap, leaving a provisional USD 16.00 buffer. Cloud Run's one-minute minimum billable time is included; see the linked model. This is not a validated production bill.

- [Low-cost Alpine V1 architecture, Terraform and deployment guide](alpine-v1/README.md)
- [Alpine V1 planning cost model and assumptions](alpine-v1/cost-model.md)
- [Alpine V1 event processing and tests](alpine-v1/worker/)

This implementation was deployed and manually tested on 14 December. The 15-minute target passed for four synthetic events; sustained freshness and actual monthly spend still require measurement. Keep the 25-shipper V2 proposal separate.


## Verified V1 deployment status - 14 December 2026

- Terraform: 27 managed resources deployed.
- Python unit tests: 6/6 passed.
- Cloud Run execution: alpine-v1-microbatch-nztfp.
- Four customer trade lanes successfully tested.
- Average observed freshness: 27.5 seconds.
- Maximum observed freshness: 29 seconds.
- Raw and staging archives verified in Cloud Storage.
- GitHub CI #78 passed in 26 seconds.
- Monthly customer budget: USD 40.
- Estimated monthly cost: USD 24.
- Estimated budget headroom: USD 16.
- Historical reliability: 58.33% overall; 2/4 lanes meet 55%.
- Cloud Scheduler remains paused to control costs.

The freshness results are from a manual synthetic test.
Sustained freshness, actual monthly cost, throughput,
duplicate handling and dead-letter behavior require validation.
V2 remains a proposed architecture, not a deployed system.
