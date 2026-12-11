# Alpine Outdoor V1 cost model — planning scenario, NOT verified bill

**Current target (professor update, 11 December 2026):** less than USD 40/month (original target: USD 20/month) in Google Cloud `europe-west3`; exclude any student/free-trial promotional credits. Dedicated GKE+Kafka (USD 202.65/month) plus Dataflow (USD 146.10/month) was USD 348.75/month **subtotal** with other services excluded. The low-cost design avoids these always-on services.

## Model assumptions (replace with observed metrics before launch)

- Ocean-only SHP01. At most 1000 published messages per five-minute batch; use a safety margin under this (e.g. 300 per batch).
- Example workload: **10,000 events/day**, 300,000/month, 2 KiB serialized event each; ~0.6 GiB/month raw event payload. Pub/Sub billable throughput may count multiple operation directions, not just publish payload.
- 288 runs/day = 8,640 Cloud Run executions/month. Example execution **15 seconds at 1 vCPU and 512 MiB**; monthly approx 129,600 vCPU-seconds and 64,800 GiB-seconds. Failed/retried/slow jobs increase costs.
- 8,640 BigQuery load jobs/month; note service quotas, pricing and query demand. 30-day raw archive and 2-day normalized staging. No other billable resources in the dedicated deployment.
- No internet egress, no paid dashboard license, no NAT gateway or external load balancer, no cross-region replication. Any additional service requires a revised estimate.
- Rate caps and on-demand workloads must be measured; defaults are not adequate for a high-volume production feed.

## Monthly allocations — spending **caps for planning**, not calculator quotes

| Category | Internal planning envelope (USD/month) |
|---|---:|
| Pub/Sub (including DLQ) | 2.00 |
| Cloud Run Jobs execution | 5.00 |
| Cloud Scheduler | 0.30 |
| GCS Standard archive + operations | 1.50 |
| BigQuery (storage, SQL, load jobs) | 4.00 |
| Logging, monitoring and alerts | 1.00 |
| Artifact Registry | 0.50 |
| Contingency | 2.00 |
| **Planning envelope** | **16.30** |
| **Headroom against current $40 cap, if envelope is met** | **23.70** |
| Historical headroom against previous $20 cap | 3.70 |

**Important:** Those numbers are *budgets assigned to categories*, not verified charges. Some services have free allowances and others accrue per-operation charges. Actual prices depend on billing region, resource use, retention and current price schedules. The envelope is not a forecast guarantee.

### Verification procedure

1. Reprice every SKU using the [Google Cloud Pricing Calculator](https://cloud.google.com/products/calculator), [Pub/Sub pricing](https://cloud.google.com/pubsub/pricing), [Cloud Run pricing](https://cloud.google.com/run/pricing), [BigQuery pricing](https://cloud.google.com/bigquery/pricing), and [Cloud Storage pricing](https://cloud.google.com/storage/pricing).
2. Load-test with realistic burst rates, event size, Pub/Sub delivery retries and BigQuery workload; measure job run seconds, GCS object operations, query bytes processed and log volume.
3. Inspect **Billing > Reports**, filtered by the project and service with credits excluded. Budget alerts at 50%, 80% and 95%; billing budgets **do not hard-stop usage**.
4. Calculate 30-day spend from actual usage and reject/resize the solution if the total exceeds the **revised $40 current-platform cap**. Do not mix this with the $375/month shared 25-shipper V2 cap ($15 average per shipper). The legacy services must be dismantled, or their charges still count.
5. For projects shared with course workshops, isolate costs by resource labels, billing export, or a separate project. The $40 current-platform target cannot ignore still-running course VMs when computing platform costs.

**Economic feasibility is not yet demonstrated.**
