# ADR 010: Tenant-scoped customer API

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirement 5: customers query their own shipment status and reliability without affecting others.

## Options considered
Direct shared BigQuery access (risk of cross-tenant data or query cost); open API (unacceptable); authenticated Cloud Run API with per-tenant authorization and limits.

## Decision
Phase two: propose authenticated API resolving identity to the tenant registry, tenant-specific datasets, request quotas and cached results; test negative access before rollout.

## Consequences
USD 25/month API/dashboard envelope shared with reporting (not additional allocation). Cache freshness and quota behavior require validation. Delay deployment until isolation passes.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
