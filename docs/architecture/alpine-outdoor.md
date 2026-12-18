
# Alpine Outdoor — Cloud Architecture

**Student:** Yashank Akula  
**Shipper ID:** SHP01  
**Freshness target:** 15 minutes  
**Reliability target:** 55% on each lane  
**Monthly cloud budget (revised):** $40 (previously $20)

## Architecture Diagram

```mermaid
flowchart TD
    A["Alpine Outdoor Ocean Events"] --> B["Pub/Sub Topic"]
    B --> C["Pub/Sub Pull Subscription"]
    S["Cloud Scheduler - Every 5 Minutes - Paused"] --> D["Cloud Run Job"]
    C --> D
    C -. Failed Delivery .-> L["Dead Letter Topic"]
    D --> E["GCS Raw Archive - 30 Days"]
    D --> F["GCS Staging - 2 Days"]
    F --> G["BigQuery Ocean Events"]
    G --> H["Deduplicated View"]
    H --> I["Shipment Status and Freshness SQL"]
    J["Historical Bookings and Schedules"] --> K["Carrier Reliability Analysis"]
    D --> M["Cloud Logging"]
```

## V1 deployed ingestion components

- Carrier updates: Publish ocean shipment events to Pub/Sub.
- Cloud Storage: Archive raw events and normalized staging files.
- Cloud Run: Manually verified ingestion; a five-minute schedule targets 15-minute freshness but is paused and sustained performance is not yet demonstrated.
- BigQuery: Make recent shipment information available.
- Delay monitoring: SQL analysis; automated Alpine freshness alerts remain pending.
- Operations dashboard: Proposed reporting interface; not deployed.

## BATCH Components

- Historical BigQuery analysis: Calculate average delays and on-time percentages.
- Reliability reports: Calculate performance from existing bookings and schedules; recurring reports are proposed.

## Customer-Specific Design

- Monitor all four Alpine Outdoor ocean shipping lanes.
- Prioritize Ningbo to Hamburg (51.2%) and Busan to Long Beach (52.8%).
- Use lightweight processing and scheduled reporting to control costs.
- Aim to keep total monthly cloud spending within the revised $40 limit; the original goal was $20.

## Revised budget context

- **Current V1 (SHP01 only):** USD 40/month, 15-minute freshness, 55% on-time arrivals on every assigned ocean lane.
- **Shared V2 (25 shippers):** USD 15 per shipper on average, USD 375/month across the platform, and one-hour freshness for Alpine Outdoor.
- The existing single-customer serverless candidate is detailed in [alpine-v1/README.md](../../alpine-v1/README.md). Its USD 24.00 monthly planning allocation is a *planning envelope*, not a verified bill. Cloud Run jobs have a 60-second minimum billable execution time.

## Design Notes

This architecture was deployed and manually tested on 14 December 2026. The LIVE components must collectively meet the 15-minute freshness target. Cloud Run jobs can be scheduled frequently for ingestion, while historical reporting can run less often. Actual cloud costs and freshness performance must be validated.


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
