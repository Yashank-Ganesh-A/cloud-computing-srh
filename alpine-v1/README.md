# Alpine Outdoor (SHP01) — low-cost production candidate

This is a **separate, deployed and manually tested** customer-specific implementation. Workshop deployments in `sessions/` and the multi-shipper V2 redesign in `docs/architecture/v2.md` are unchanged.

## Budget update (11 December 2026)

The professor increased the current SHP01 budget from USD 20 to **USD 40/month**. This implementation remains intentionally cost-focused: retaining the revised USD 24.00 *planning allocation* includes the one-minute minimum billing of Cloud Run Jobs and leaves USD 16.00 provisional headroom, but this allocation has not been validated against GCP pricing or a running workload. The separate 25-shipper V2 budget is USD 15 per shipper on average, USD 375 total, with a one-hour freshness requirement. Do **not** substitute the USD 40 current-platform cap for the shared V2 cap.

## Customer acceptance gates

| Requirement | Acceptance |
|---|---|
| Ocean-only | Ignore other shippers and AIR events; only SHP01's four assigned ocean routes |
| Freshness | Event published to query-visible BigQuery record in under 15 minutes (p95; observe worst case) |
| Reliability | Report on-time within planned arrival +24 h on **every** lane; target at least 55% |
| Monthly spend | Total cloud bill attributable to this deployment under revised USD 40 (original limit USD 20), without relying on credits |

**Reliability is a carrier service outcome, not a feature the pipeline can guarantee.** Existing verified results are 2/4 lanes passing: CNNGB–DEHAM 51.16%, KRPUS–USLGB 52.78%, NLRTM–USHOU 58.54%, GBFXT–CNSHA 72.22%. Those must be reported honestly rather than marked as passing.

## Architecture

```mermaid
flowchart TD
    A["Ocean carrier events / existing generator\nSHP01 only"] --> B["Managed Pub/Sub topic"]
    B --> C["Pub/Sub pull subscription\n7-day retention, DLQ after retries"]
    S["Cloud Scheduler · every 5 min"] --> J["Cloud Run Job · one task"]
    C --> J
    J --> R["GCS raw JSONL · 30-day archive"]
    J --> T["GCS normalized staging · 2 days"]
    T --> Q["BigQuery load job · append"]
    Q --> D["BigQuery deduplicated view\nevent_id"]
    D --> V["Freshness and shipment status SQL"]
    X["Existing bookings and schedules"] --> W["Historical lane reliability\nbookings + schedules"]
    J --> M["Cloud Logging · failure monitoring"]
    C -. Failed delivery .-> L["Pub/Sub dead-letter topic"]
```

This design avoids dedicated GKE nodes, Kafka brokers, Dataproc clusters, Databricks workloads and an always-on Dataflow job. Those remain as educational workshop examples. Pub/Sub is managed but **is not a webhook endpoint**; publish with the existing generator's `--sink pubsub` or a separately authenticated carrier integration.

## Implementation and safety

- An isolated Terraform module lives in `alpine-v1/terraform`. It **does not modify** existing Terraform state.
- A Cloud Run Job pulls up to **1,000** messages per execution, validates SHP01/mode/lane, copies raw and normalized records to GCS, starts a BigQuery load, then acknowledges successful messages. Malformed events remain for Pub/Sub retries/dead lettering.
- Batch retries may append the same event again; **query the `events_deduplicated` view**, not the raw `ocean_events` table, when counting events.
- Use `published_at` for platform freshness measurement; `event_time` is the carrier event time and can legitimately be late.
- Historical on-time KPIs require the **existing bookings and schedules** tables. A 'DELAYED' event is *not* equivalent to arriving over 24 hours after planned arrival.
- The scheduler starts **paused**, so applying Terraform alone doesn't start recurring jobs. Cloud resources such as GCS and Pub/Sub storage may nevertheless incur charges.

## Deployment and remaining production acceptance checklist

1. Select the billable project, inspect existing resources/budget, ensure Cloud Billing access, and run tests: `python -m unittest discover -s alpine-v1/tests -v`.
2. From `alpine-v1/worker`, build and push a container to a **new** Artifact Registry repository. Use a digest-pinned image (`...@sha256:...`), not a mutable `:latest` tag.
3. Copy `alpine-v1/terraform/terraform.tfvars.example` to `terraform.tfvars` and set your project, globally unique bucket and digest. Do not commit `terraform.tfvars`.
4. Run `terraform fmt -check`, `terraform init`, `terraform validate`, `terraform plan` from `alpine-v1/terraform`. Inspect the planned service APIs, IAM permissions and storage costs before `terraform apply`.
5. Publish a **small SHP01 OCEAN** test batch using the existing generator:
   ```bash
   cd event-generator
   pip install -r requirements-sinks.txt
   python -m generator stream --mode ocean --sink pubsub \
     --pubsub-topic "projects/PROJECT_ID/topics/alpine-v1-ocean-events" --count 30 --rate 0
   ```
   The generator may also emit other shippers; these are intentionally filtered.
6. Manually run the job: `gcloud run jobs execute alpine-v1-microbatch --region=europe-west3 --wait`. Confirm the raw objects, BigQuery rows, DLQ, permissions and deduplicated counts.
7. Test failures, job retries, backlog behavior and IAM least privilege. Confirm no duplicate event IDs in view.
8. Set cloud cost alerts and a **measured** freshness/backlog alert. Only after tests and a cost forecast pass, unpause the scheduler using Terraform (`paused = false`) and deploy.
9. Keep the existing platform available during verification, then **explicitly** drain and remove old billable infrastructure through the corresponding stateful Terraform projects. Merely adding this design does not reduce costs.
10. Measure the actual billing report excluding credits for 30 days. Revert to the old pipeline if correctness/freshness fails; pause new scheduler before rollback.

## Capacity / service-level warnings

Five-minute scheduling **does not guarantee** a sub-15-minute SLA. Cold starts, pull size, transient errors, BigQuery load latency and queue backlog all contribute. One job pulls at most 1,000 messages each time (approximately **200 messages/minute** steady state). If average inbound volume exceeds that, backlog grows indefinitely. Increase the drain rate with multiple pulls/tasks and reprice before production. A failed Cloud Run execution may defer processing beyond 15 minutes; define paging and recovery.

BigQuery load jobs and raw GCS staging incur retention and API overhead. Cloud Scheduler's and Cloud Run's regional availability must be checked. The design has no guaranteed 99.5% service SLA and no implemented cross-region disaster recovery; those belong to the separate V2 requirements.

See [cost worksheet](cost-model.md), [SQL checks](queries.sql), and [decision record](../docs/adr/005-alpine-v1-budget-redesign.md).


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
