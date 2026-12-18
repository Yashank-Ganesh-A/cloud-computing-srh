# ADR 007: Regional managed services and cross-region recovery

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirement 3: 99.5% monthly availability, survive zone loss, regional RPO at most one hour.

## Options considered
One region only (cannot meet region loss target); active-active two regions (higher fixed cost); regional managed services plus cross-region backup and tested recovery.

## Decision
Propose regional managed services, periodic data replication, secondary-region restoration runbook and recovery drills.

## Consequences
USD 35/month planning allocation for recovery. RPO ≤1h and proposed RTO ≤2h remain untested; require replication monitoring and actual availability measurement. Restore metadata, access policies and eligible data without reinstating deleted tenants.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
