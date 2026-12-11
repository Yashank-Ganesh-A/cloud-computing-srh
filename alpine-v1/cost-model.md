# Alpine Outdoor V1 — revised monthly cost estimation (11 December 2026)

**Customer:** Alpine Outdoor (SHP01), ocean-only, four lanes. **Current budget:** USD 40/month (previously USD 20). **Freshness:** within 15 minutes. **Carrier on-time target:** 55% on each lane.

**Status:** Design-stage estimate; no running production billing sample or demonstrated 15-minute SLA. USD amounts are planning allocations, not guaranteed provider invoices.

## V1 architectural change

| Legacy workshop stack | Lower-cost customer-specific production candidate |
|---|---|
| Kafka on permanently provisioned GKE | Managed Pub/Sub |
| Always-running Dataflow | 5-minute Cloud Scheduler + Cloud Run Job |
| Spark/Dataproc and Databricks experiments | Retain only for coursework, not as production dependencies |
| BigQuery and Cloud Storage | Keep with scheduled loads, limited archive retention |
| Terraform and GitHub Actions | Keep for reproducible infrastructure and CI |

The dedicated low-cost module is in `alpine-v1/terraform`, with processing code in `alpine-v1/worker`. The scheduler is **paused by default**. Changing GitHub files has not deployed infrastructure or updated the Cloud Billing budget.

## Legacy versus revised V1

| Measure | USD/month |
|---|---:|
| Professor's revised V1 limit | **40.00** |
| Legacy Kafka/GKE subtotal | 202.65 |
| Legacy Dataflow subtotal | 146.10 |
| **Legacy estimated subtotal (other services excluded)** | **348.75** |
| Legacy subtotal over revised limit | 308.75 |
| **Revised serverless planning envelope** | **24.00** |
| **Provisional headroom under revised limit** | **16.00** |

The legacy estimate is a **lower bound** on the total legacy platform bill because BigQuery, storage, messaging, monitoring and networking were excluded. The new USD 24 allocation should not be mistaken for proven consumption.

## Explicit workload and billing model

- Location: `europe-west3` (Frankfurt). Assume 30 days of operation.
- Incoming example: 10,000 ocean events/day, 2 KiB/event, 300,000 events/month (~0.57 GiB of event payload, before storage overhead, replication, retries and Pub/Sub accounting).
- Schedule: every 5 minutes = 288 starts/day = **8,640 Cloud Run Job executions per 30 days**.
- Container: **1 vCPU, 0.5 GiB RAM**, one task.
- **Critical correction:** Cloud Run **Jobs** are billed on an instance basis with a **minimum of 60 seconds per execution**, even if processing completes in 15 seconds. Thus 8,640 executions use **at least 518,400 vCPU-seconds and 259,200 GiB-seconds**, not 129,600/64,800.
- At Google's listed default instance-based *Jobs* rates of USD 0.000018/vCPU-second and USD 0.000002/GiB-second, the **no-free-allowance floor for Cloud Run alone is USD 9.85/month** (518,400 × 0.000018 + 259,200 × 0.000002). This illustrative floor assumes each execution finishes in <= 60 seconds, one task, and those listed USD rates; retries or longer jobs cost more.
- At **two billable minutes** per execution, the analogous no-free-allowance Cloud Run amount is **USD 19.70/month** before other services.
- Google offers monthly Cloud Run free usage aggregated by billing account (not student promotional credits). The amount available here is unknown because other workshop projects may also consume it. Conservatively, the allocation below **does not subtract free usage**.
- BigQuery load-job assumption: up to one standard batch load per run (~288/day), within the published 1,500 load jobs/table/day limit. Native standard load jobs use shared slots at no charge, but query and storage usage still matter.
- Raw Cloud Storage data retained 30 days; staged normalized objects retained 2 days. BigQuery storage retention and SQL bytes scanned depend on workload.
- Cloud Scheduler has a per-job monthly price and up to three free jobs per billing account; this scenario allocates USD 0.30 to cover possible scheduler and incidental use rather than relying on free jobs.
- Assumes no commercial dashboard, cross-region recovery, external NAT gateway, load balancer, paid support, or internet egress. Add these before production if required.

Sources (checked 11 December 2026): [Cloud Run pricing and one-minute minimum](https://cloud.google.com/run/pricing), [Cloud Scheduler pricing](https://cloud.google.com/scheduler/pricing), [BigQuery pricing](https://cloud.google.com/bigquery/pricing), [BigQuery load quotas](https://cloud.google.com/bigquery/quotas), [Cloud Storage pricing](https://cloud.google.com/storage/pricing), [Pub/Sub pricing](https://cloud.google.com/pubsub/pricing).

## Revised cost allocation (budget planning, not measured charges)

| Service | Proposed USD/month envelope | Why |
|---|---:|---|
| Pub/Sub + dead lettering | 2.00 | Ocean-only messaging, retries, small events |
| Cloud Run Jobs | 11.00 | 8,640 executions, minimum 60 s billed per run; tight margin if runtimes increase |
| Cloud Scheduler | 0.30 | Scheduled invocations |
| Cloud Storage | 2.00 | 30-day raw archive, 2-day staging, object operations |
| BigQuery | 4.00 | Storage, limited SQL reporting; standard batch loads |
| Logging, Monitoring & alerts | 1.00 | Monitor failures and freshness |
| Artifact Registry | 0.70 | Container image storage |
| Contingency | 3.00 | Unplanned charges and small usage spikes |
| **Target planning allocation** | **24.00** | **Below USD 40 on paper only** |
| **Planned headroom** | **16.00** | Not a guaranteed saving |

**Sensitivity:** Cloud Run's 60-second minimum makes five-minute scheduling materially more expensive than the earlier USD 16.30 allocation suggested. A 120-second billable duration may exceed the USD 11.00 Cloud Run allocation. Total cloud spend can exceed USD 40 if run duration, message throughput, query consumption or older workshop resources are higher than assumed.

## Operational acceptance tests before claiming under-budget

1. Build pinned image, run `terraform init`, `terraform validate`, and inspect `terraform plan` in isolation; confirm Scheduler remains paused.
2. Run representative batches and record actual job **billable** duration, CPU, memory, Pub/Sub throughput, GCS operations, and BigQuery load/query metrics. Test 1-minute, 2-minute and failure/retry cases.
3. Demonstrate event publish-to-query-visible time of **less than 15 minutes** under average and peak load, including backlogs; batch size is limited to 1,000 per run (~200/minute if perfectly drained). A five-minute schedule alone proves nothing about freshness.
4. Calculate a monthly service-by-service projection from **GCP Pricing Calculator** using actual observations. Check billing-account currency (possibly EUR); convert the lecturer's USD 40 reference using the applicable accounting rate before configuring billing alerts.
5. Set alert levels at 50%, 90% and forecast 100% of the approved **billing-currency** budget. Cloud budgets notify rather than hard-stop usage.
6. Attribute charges to the target project; remove still-running legacy GKE/Kafka/Dataflow only after testing and rollback planning. Follow at least one full month of charges excluding promotional credits.
7. For customer reliability, report carrier performance from bookings and schedules. Current historical rates fail on two of four lanes; no infrastructure selection makes those pass automatically.

## Separate V2 evolution budget

**Do not replace V2 costs with V1 values.** Shared V2 is a separate 25-shipper platform: **USD 15/shipper/month average, USD 375/month total**, Alpine freshness relaxed to one hour. Preliminary V2 allocation: **USD 275/month total**, with **USD 100 planning headroom**; still unverified.
