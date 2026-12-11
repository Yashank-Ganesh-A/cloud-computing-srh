# ADR 002: Choose Pub/Sub over dedicated Kafka

## Status
Proposed

Date: 2026-12-10

## Context
Launch customer: Alpine Outdoor (SHP01).

- Transport mode: Ocean only.
- Freshness target: 15 minutes.
- Reliability target: 55% on every lane.
- Revised V1 monthly budget: USD 40 (previously USD 20).

Both Kafka and Pub/Sub were explored during the workshops.
The estimated monthly cost of Kubernetes infrastructure
supporting Kafka is USD 202.65 before applicable credits.

This exceeds the customer budget.

## Options considered

1. **Kafka on GKE:** Provides event replay, partitioning
   and control over messaging infrastructure, but requires
   cluster maintenance and continuously available resources.

2. **Google Cloud Pub/Sub:** Provides managed messaging
   without maintaining dedicated Kafka brokers.
   Costs depend on message volume and retention.

## Decision

We propose Google Cloud Pub/Sub for the customer-specific
production architecture because Alpine Outdoor prioritizes
low cost and does not require second-level freshness.

Kafka remains part of the existing workshop implementation.

## Consequences

- **Cost:** Avoid dedicated Kafka infrastructure.
  Actual Pub/Sub production costs must be estimated.

- **Freshness:** Aim for updates within 15 minutes.
  End-to-end ocean freshness must be tested.

- **Complexity:** Less infrastructure maintenance, but
  subscriptions, retries and monitoring are still required.

- **What gets harder:** Kafka compatibility, portability
  and replay behavior require additional consideration.
