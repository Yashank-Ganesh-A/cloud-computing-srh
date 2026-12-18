# Cost estimate

Launch customer: SHP01 - Alpine Outdoor
Current single-shipper budget (revised): USD 40/month (original limit: USD 20)
Freshness target: 15 minutes
Reliability target: 55% on time on every lane

## What you've spent so far

Source: Google Cloud Billing Reports.
Period: November 16 to December 10, 2026.
Promotional credits excluded; other savings retained.

| Service | Spent so far | What it was |
|---|---:|---|
| Compute Engine | EUR 5.26 | Virtual machines |
| Kubernetes Engine | EUR 0.00 | Cluster after savings |
| Dataflow | EUR 4.32 | Data processing |
| Dataproc | Not separately reported | Spark processing |
| BigQuery | EUR 0.02 | Storage and SQL queries |
| Cloud Storage | EUR 0.91 | Event archives |
| Pub/Sub | EUR 0.00 | Event messaging |
| App Engine | Not separately reported | Application hosting |
| Cloud Monitoring | EUR 0.36 | Monitoring and alerting |
| Networking | EUR 0.00 | Networking after savings |
| **Total** | **EUR 10.87** | Before promotional credits |

## What it would cost for a month in production

Source: Google Cloud Pricing Calculator, December 10, 2026.
Region: Frankfurt (europe-west3).
Monthly operating time: 730 hours.

| Part of the platform | What runs | Per month |
|---|---|---:|
| Kubernetes and Kafka | One e2-standard-4 node, 30 GiB balanced disk | USD 202.65 |
| Dataflow | One e2-standard-2 streaming worker | USD 146.10 |
| **Estimated subtotal** | | **USD 348.75** |

Pricing calculator:
https://cloud.google.com/products/calculator

Assumptions and limitations:
- Dataflow uses an assumed 30 GiB HDD disk.
- Streaming Engine is enabled with 100 GiB legacy data processing assumed.
- Actual Streaming Engine usage and billing mode are not verified.
- BigQuery, Cloud Storage, Pub/Sub, monitoring, networking and other workload-dependent costs are not included in this subtotal.
- Applicable GKE free-tier credits have not been verified.
- No committed use discounts are assumed.

## Against the budget

- Revised current-platform budget: USD 40 per month (previously USD 20).
- Estimated legacy infrastructure subtotal: USD 348.75 per month (other variable costs excluded).
- Estimated legacy budget excess against the revised USD 40 cap: USD 308.75.
- This legacy subtotal is 8.72 times the revised customer budget.
- Kubernetes is the most expensive estimated component because Kafka requires continuously available infrastructure.

## Proposed cost optimization

Alpine Outdoor uses ocean transport only and prioritizes cost.

Replace dedicated Kafka and Kubernetes infrastructure with managed Pub/Sub where feasible. Evaluate scheduled serverless processing and BigQuery instead of continuously running Dataflow.

The tradeoff is reduced real-time processing capability and potentially higher processing latency.

The redesigned platform must be tested against the 15-minute freshness target and the 55% on-time reliability target for every assigned lane.

Meeting the revised USD 40 current-platform budget has not yet been demonstrated with measured workloads.

## Workshop 11 - Redesigned platform cost estimate

**Professor's latest clarification (11 December 2026):** Alpine Outdoor's current V1 budget is now USD 40/month. The **shared-platform redesign** is *not* USD 40 per Alpine shipper: it is USD 15 per shipper/month on average for 25 shippers (USD 375/month total). Alpine's freshness requirement for that redesign is relaxed to one hour. V1 retains its 15-minute target.


Launch customer: SHP01 - Alpine Outdoor.

Updated requirements:
- 25 shippers.
- Four times the current event volume.
- USD 15 average monthly budget per shipper.
- USD 375 total monthly budget.
- Alpine freshness target: 60 minutes.

### Storage baseline

Current BigQuery storage: approximately 0.0357 GiB.
Projected workshop storage at four times volume:
approximately 0.1428 GiB.

Raw archive measurement was attempted but did not
complete. Production monthly storage and traffic
remain unknown.

### Preliminary monthly cost allocations

| Part | Shared or per shipper | Per month, all 25 (USD) | Per shipper (USD) |
|---|---|---:|---:|
| Pub/Sub | Variable | 10 | 0.40 |
| Cloud Run processing | Variable | 40 | 1.60 |
| BigQuery | Variable | 50 | 2.00 |
| Cloud Storage | Variable | 25 | 1.00 |
| Disaster recovery | Variable | 35 | 1.40 |
| Monitoring and logging | Shared | 15 | 0.60 |
| SFTP ingestion | Shared | 20 | 0.80 |
| API and dashboard | Variable | 25 | 1.00 |
| Development and CI/CD | Shared | 20 | 0.80 |
| Benchmark processing | Shared | 10 | 0.40 |
| Contingency | Shared | 25 | 1.00 |
| Total | | 275 | 11.00 |

### Budget comparison

- Total monthly budget: USD 375.
- Preliminary monthly allocation: USD 275.
- Average allocation per shipper: USD 11.
- Remaining monthly budget: USD 100.

### Cost of the 26th shipper

Shared monthly allocation: USD 90.
Variable monthly allocation: USD 185.

Assuming equal tenant usage and sufficient shared
capacity, the marginal cost of the 26th shipper
is USD 185 / 25 = USD 7.40 per month.

Projected total for 26 shippers: USD 282.40.
Projected average: USD 10.86 per shipper.

### Assumptions and limitations

- Replace continuously running GKE and Dataflow
  with shared serverless processing.
- Schedule processing every 30 minutes.
- Include cross-region recovery and weekly rail CSVs.
- Include future API and benchmark functionality.
- Assume equal average usage for marginal costing.
- These figures are planning allocations, not
  verified Google Cloud Pricing Calculator results.
- Validate monthly traffic, storage retention,
  query volumes, compute usage and replication costs.
- Budget compliance has not yet been demonstrated.

Pricing validation:
https://cloud.google.com/products/calculator

## Alpine SHP01 original V1 budget-optimized candidate (December 11, 2026)

**Note:** The original USD 16.30 allocation understated Cloud Run's minimum billable runtime. Use the corrected USD 24.00 scenario and [detailed assumptions](../alpine-v1/cost-model.md).

A separate five-minute Pub/Sub / Cloud Run Job / Cloud Storage / BigQuery design was deployed and manually tested; see [alpine-v1/README.md](../alpine-v1/README.md) with its [planning cost model](../alpine-v1/cost-model.md). Updated **USD 24.00** is a **planning cost allocation, not measured spending or proof of compliance**. It accounts for Cloud Run Jobs' one-minute minimum billing per execution, including a USD 11.00 Cloud Run allocation. Against the revised USD 40 V1 cap, this yields USD 16.00 of *provisional* headroom. It is not demonstrated cost compliance. This does not replace the 25-shipper V2 USD 375 budget and USD 275 allocation above. Deployment and the four-lane manual freshness test passed on 14 December 2026. Sustained freshness and billing validation remain outstanding.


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
