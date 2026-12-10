# Cost estimate

Launch customer: SHP01 - Alpine Outdoor
Monthly budget: USD 20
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

- Customer budget: USD 20 per month.
- Estimated infrastructure subtotal: USD 348.75 per month.
- Estimated budget excess: USD 328.75.
- The estimated subtotal is 17.44 times the customer budget.
- Kubernetes is the most expensive estimated component because Kafka requires continuously available infrastructure.

## Proposed cost optimization

Alpine Outdoor uses ocean transport only and prioritizes cost.

Replace dedicated Kafka and Kubernetes infrastructure with managed Pub/Sub where feasible. Evaluate scheduled serverless processing and BigQuery instead of continuously running Dataflow.

The tradeoff is reduced real-time processing capability and potentially higher processing latency.

The redesigned platform must be tested against the 15-minute freshness target and the 55% on-time reliability target for every assigned lane.

Meeting the USD 20 budget has not yet been demonstrated.
