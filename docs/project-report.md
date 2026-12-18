# Project report — Freight Analytics Platform

**Student:** Yashank Akula | **University:** SRH Hamburg | **Customer:** Alpine Outdoor (SHP01)

## 1. Architecture and why

I built the workshop platform using Kafka on GKE for ocean events, Pub/Sub for air events, Dataflow, Cloud Storage and BigQuery. I compared Spark on Dataproc and Databricks for batch, replay and lakehouse analysis. That architecture is useful for learning, but continuous infrastructure was too expensive for my ocean-only customer. I deployed a separate Alpine V1 in Frankfurt on 14 December. It consumes Pub/Sub events in a Cloud Run Job, archives raw data, loads normalized data into BigQuery and deduplicates by event ID. SQL provides shipment status and historical carrier reliability; a customer-facing dashboard is proposed, not deployed. The scheduler is configured for five-minute runs but remains paused to protect the budget.

```mermaid
flowchart LR
    A["SHP01 ocean events"] --> B["Pub/Sub pull subscription"]
    B --> C["Cloud Run Job: validate, filter, normalize"]
    S["Cloud Scheduler: every 5 min (paused)"] -. trigger .-> C
    C --> R["GCS raw archive: 30d"]
    C --> T["GCS staging: 2d"]
    T --> Q["BigQuery load + deduplicated view"]
    Q --> O["Shipment status / freshness SQL"]
    H["Historical bookings + schedules"] --> L["Lane reliability SQL"]
    B -. retries .-> D["Dead-letter topic"]
```

See [V1 deployment guide](../alpine-v1/README.md) and [test results](../alpine-v1/test-results.md).

## 2. Service choices and trade-offs

- **Kappa-style instead of Lambda:** I prefer one event-processing path and replayable raw archives rather than two separately maintained production pipelines. Batch and stream results matched 12/13 rows in the workshop; the extra NULL group shows why schema normalization matters. [ADR 001](adr/001-processing-pattern.md).
- **Pub/Sub and scheduled Cloud Run instead of continuously running Kafka/GKE/Dataflow:** the legacy infrastructure subtotal was USD 348.75/month, far above USD 40. I accepted microbatch latency and the need to monitor backlog to lower the planning allocation to USD 24. [ADR 002](adr/002-messaging-service.md), [ADR 005](adr/005-alpine-v1-budget-redesign.md).
- **BigQuery for operational SQL instead of a dedicated Spark or Databricks production layer:** managed SQL fits the workload and avoids another continuously managed compute layer. Databricks remains valuable for historical analysis and ML experiments. Query cost still needs controls. [ADR 003](adr/003-analytics-platform.md).

## 3. What I tried, what failed, what I changed

- **Worker error:** the first Cloud Run execution failed because Pub/Sub returned a DatetimeWithNanoseconds object without ToDatetime(). I corrected timestamp conversion, rebuilt the pinned image and redeployed through Terraform. The next fresh four-lane test succeeded.
- **Cost and availability of compute:** I initially used GKE and Dataflow; the estimated USD 348.75 monthly subtotal exceeded the revised cap by USD 308.75. I scaled GKE nodes to zero and stopped continuous jobs when not needed, then implemented the separate serverless candidate.
- **Production readiness:** CI initially failed due to missing files and later caught an intentional Terraform formatting error. After correcting these, checks passed (CI #78). I tested the workshop AIR monitoring alert at three minutes, received the email and restored the ten-minute threshold. The Freight platform monitoring dashboard was verified on 18 December; it is not an Alpine customer dashboard.

## 4. Meeting the targets: freshness, reliability, budget

| V1 target | Evidence and result |
|---|---|
| 15-minute freshness | Four manually published synthetic ocean events, one per lane, became query-visible in 26–29 seconds; mean 27.5 s, max 29 s. PASS for the test only; no continuous scheduler or peak-load SLA test. |
| At least 55% on time on every lane | BigQuery bookings joined to schedules; arrival within planned arrival +24 h. 91/156 shipments on time (58.33% overall); only 2/4 lanes meet their target. |
| USD 40/month | USD 24 monthly planning allocation, USD 16 provisional headroom. Actual billing not validated. Historical coursework expense EUR 10.87 (16 Nov–10 Dec, before promotional credits) is not V1 monthly spend. |

| Lane | On time / shipments | Rate | Status |
|---|---:|---:|---|
| CNNGB–DEHAM | 22/43 | 51.16% | FAIL (3.84 percentage points short) |
| KRPUS–USLGB | 19/36 | 52.78% | FAIL (2.22 points short) |
| NLRTM–USHOU | 24/41 | 58.54% | PASS |
| GBFXT–CNSHA | 26/36 | 72.22% | PASS |

I would investigate carrier choices and compare price and reliability on the two failing lanes. Cloud architecture alone cannot improve physical carrier punctuality. I would test sustained freshness, backlog, deduplication, dead lettering and measure monthly billing before claiming full compliance. See [metrics](metrics.md) and [cost evidence](cost-estimate.md).

## 5. The redesign

I propose shared regional Pub/Sub and Cloud Run for 25 shippers with tenant-specific GCS paths, BigQuery datasets, IAM and a tenant registry. I would onboard and delete data through approved Terraform workflows (including replicas and replay protection), use separate test and production environments, and add on-call runbooks. Cross-region backups support recovery targets of at most one hour of data loss and two hours to restore; 99.5% availability is a target, not a demonstrated SLA. I propose weekly rail SFTP CSV ingestion on CNCKG–DEDUI and CNWUH–DEHAM, with a one-hour processing target after receipt. The authenticated API and daily market benchmarks are phase two, after isolation and privacy checks; benchmark groups below five shippers are suppressed.

```mermaid
flowchart LR
    OE["Carrier events: 25 shippers"] --> P["Shared Pub/Sub"]
    RE["Monday rail CSV"] --> SF["SFTP intake and validation"]
    SF --> P
    P --> C["Shared Cloud Run jobs: validate + route"]
    SC["Scheduler: every 30 min"] -. trigger .-> C
    subgraph TD["Tenant data and access (repeat for 25 shippers)"]
        G["Cloud Storage: tenant raw + staging"] --> B["BigQuery: tenant dataset"]
        B --> D["Own-data dashboard via IAM"]
    end
    C --> G
    G --> DR["Cross-region backup + recovery"]
    B --> DR
    B -. phase 2 .-> API["Authenticated API and quotas"]
    B -. phase 2 .-> BEN["Privacy-safe daily benchmark"]
    TR["Tenant registry + Terraform"] -. onboard / delete .-> TD
    CI["GitHub Actions + test environment"] -. approved deployments .-> C
```

Alpine's freshness target relaxes to one hour. My 30-minute schedule and assumed 40,000 events/day imply about 28 events/minute against the current batch cap of 33/minute. Ten times V1 traffic is about 69/minute, so I would increase capacity or frequency, then recalculate costs. Other tenants' tighter targets need separate tests and policies.

The V2 allocation is USD 275/month for 25 shippers, USD 11 per shipper versus a USD 15 average cap, leaving USD 100 headroom. Shared allocation USD 90; variable USD 185; the estimated marginal 26th shipper costs USD 7.40 assuming equal use. All are planning figures.

My migration would prepare tenant infrastructure, run V1 and V2 in parallel for seven days, test Alpine first, then switch after reconciliation and access checks. The transition month is estimated at USD 280.60 excluding backfill (USD 275 + seven days of USD 24/month V1). Tenant isolation and cutover are the riskiest gates: if checks fail, retain or return to V1 routing and replay missing eligible events, excluding deleted tenant data. V2 is designed, not deployed.

**After the board:** I presented on 16 December 2026 and no changes were requested, as confirmed on 18 December. I nevertheless reconciled the written V1 deployment status and migration cost with the presentation and documented remaining validation; these are documentation corrections, not new professor requirements.

See [V2 architecture](architecture/v2.md), [impact and priorities](redesign/impact.md), [migration plan](redesign/migration-plan.md), [ADRs](adr/), [final slides](presentation/Alpine_Outdoor_Unique_Architectures.pptx), and [AI usage log](../prompts/README.md).
