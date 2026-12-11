# ADR 003: Choose BigQuery for production analytics

## Status
Proposed

Date: 2026-12-10

## Context

Launch customer: Alpine Outdoor (SHP01).

- Freshness target: 15 minutes.
- Reliability target: 55% on every lane.
- Revised current-platform monthly budget: USD 40 (previously USD 20).

BigQuery successfully analyzed 156 customer shipments.
Overall reliability was 58.33%, but two lanes failed
the customer reliability target.

Databricks was explored in Session 9 using Delta Lake,
Spark, bronze/silver/gold layers and MLflow.

## Options considered

1. **BigQuery:** Serverless SQL analytics with managed
   storage and usage-based pricing.

2. **Databricks:** Lakehouse architecture supporting
   Spark processing, Delta Lake and machine learning.

## Decision

We propose BigQuery as the primary production analytics
platform because Alpine Outdoor requires affordable
shipment monitoring and historical reliability analysis.

Databricks remains useful for experimentation,
advanced analytics and machine learning.

## Consequences

- **Cost:** Historical BigQuery expenditure was EUR 0.02.
  Production costs depend on storage and query volume.

- **Freshness:** Target updates within 15 minutes.
  Actual end-to-end freshness requires verification.

- **Complexity:** BigQuery reduces infrastructure
  management and integrates with existing GCP services.

- **What gets harder:** Advanced Spark workflows,
  Delta Lake features and integrated ML experimentation
  may require additional services.
