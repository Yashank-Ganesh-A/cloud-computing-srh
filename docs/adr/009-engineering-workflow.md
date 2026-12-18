# ADR 009: Shared environments and controlled deployments

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirement 4: five engineers, test/prod isolation, no manual production changes, on-call runbooks.

## Options considered
Local Terraform state and manual changes; separate project per shipper; shared test/prod environments with remote state and PR-controlled CI/CD.

## Decision
Propose separate test and production environments, remote state with restricted IAM and locking, reviewed PR and pipeline approvals, least-privilege CI and documented runbooks.

## Consequences
USD 20/month development and CI/CD allocation plus shared monitoring. More setup and approvals, less drift and safer rollback. Test tenant isolation and migration before deployment.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
