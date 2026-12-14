# Project Report - Freight Analytics Platform

Student: Yashank Akula
University: SRH Hamburg
Launch customer: Alpine Outdoor (SHP01)

## 1. Architecture and why

The freight analytics platform processes shipment events
using Google Cloud services.

Kafka on GKE handles ocean events, while Pub/Sub handles
air events. Dataflow processes events, BigQuery supports
analytics, and Cloud Storage retains historical events.

Dataproc supports batch processing and replay.
Databricks was explored for lakehouse analytics and ML.

Alpine Outdoor requires ocean shipment monitoring,
15-minute freshness, 55% reliability on every lane,
and a revised monthly budget of USD 40 (original USD 20).

A Kappa-style architecture is preferred to reduce
processing complexity and duplicated infrastructure.

The existing workshop architecture is functional,
but its estimated production cost exceeds the budget.

## 2. Service choices and tradeoffs

Kafka provides event replay and partitioning, but
requires continuously available infrastructure.

Pub/Sub is proposed as a lower-maintenance messaging
alternative for Alpine Outdoor.

BigQuery is preferred for SQL analytics because it
provides serverless processing and usage-based pricing.

Databricks remains useful for advanced analytics,
Delta Lake and machine learning experimentation.

Kappa is preferred over Lambda to reduce duplicated
processing logic and infrastructure complexity.

Cloud Monitoring provides operational visibility,
while GitHub Actions automates Terraform and Python checks.

These decisions are documented in ADR 001, 002 and 003.
The proposed production architecture still requires
cost and freshness validation.

## 3. What I tried, what failed, what I changed

During the workshops, I implemented batch processing,
streaming pipelines, event replay and reliability analysis.

The Lambda and Kappa comparison matched 12 of 13 rows.
One difference remained unresolved.

During CI/CD testing, Python checks initially failed
because pipeline files and sample data were missing
from the GitHub repository.

I added the required files and successfully passed
the Terraform and Python checks.

I deliberately introduced a Terraform formatting error
on a separate branch. CI detected the error.
After correcting it, all checks passed and I merged
the pull request into the main branch.

I tested monitoring by reducing the alert threshold
from 10 minutes to 3 minutes and publishing a test event.

The email alert was received successfully.
I cleared the backlog and restored the 10-minute
threshold. The monitoring incident was resolved.

## 4. Meeting the targets: freshness, reliability, budget

### Freshness

Target: 15 minutes.
The monitoring alert was successfully tested.
However, end-to-end ocean shipment freshness
has not yet been verified.

### Reliability

Target: At least 55% on time on every lane.

| Trade lane | On-time rate | Result |
|---|---:|---|
| CNNGB - DEHAM | 51.16% | FAIL |
| KRPUS - USLGB | 52.78% | FAIL |
| NLRTM - USHOU | 58.54% | PASS |
| GBFXT - CNSHA | 72.22% | PASS |

Total shipments: 156.
On-time shipments: 91.
Overall reliability: 58.33%.

Only two of the four lanes meet the customer target.

### Budget

Revised single-customer monthly budget: USD 40 (original USD 20).
Historical expenditure: EUR 10.87.
Estimated Kubernetes cost: USD 202.65 per month.
Estimated Dataflow cost: USD 146.10 per month.
Estimated subtotal: USD 348.75 per month.
Estimated legacy infrastructure budget excess against USD 40: USD 308.75.

The legacy estimated architecture exceeds the budget.

A separate serverless candidate has a revised USD 24.00/month
cost allocation, including one-minute minimum Cloud Run Job
billing, leaving a hypothetical USD 16.00 under the new USD 40
cap. This estimate is not confirmed through deployment or billing.
Other workload-dependent costs are not included.

A lower-cost serverless architecture is proposed,
but its production cost and freshness require validation.

## 5. The redesign

The professor's 11 December 2026 update distinguishes two budgets:

- **Current Alpine Outdoor platform:** USD 40/month, ocean only, freshness within 15 minutes, at least 55% on-time arrivals on every assigned lane.
- **Shared redesign for 25 shippers:** USD 375/month total = USD 15 per shipper on average, Alpine freshness relaxed to one hour, four times the original traffic, and additional tenancy/recovery/rail requirements.

The proposed multi-tenant V2 architecture is documented in [architecture/v2.md](architecture/v2.md), [redesign/impact.md](redesign/impact.md), and [redesign/migration-plan.md](redesign/migration-plan.md). The preliminary V2 cost envelope is USD 275/month (USD 11 per shipper, USD 100 planned headroom). These values are allocations, not a measured cost estimate. V2 has not been deployed or validated.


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
