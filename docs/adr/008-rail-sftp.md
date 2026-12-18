# ADR 008: Weekly rail SFTP ingestion

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirement 8: CNCKG–DEDUI and CNWUH–DEHAM operators send Monday CSVs; no event stream.

## Options considered
Manual file imports (not routine); build streaming integration (source unavailable); scheduled secure file intake and validation.

## Decision
Propose SFTP intake with file identity, schema checks, tenant routing, event IDs, duplicate protection and quarantine; publish validated records to shared Pub/Sub.

## Consequences
USD 20/month shared SFTP planning allocation. Target visibility within one hour of file receipt, not actual movement; weekly source gaps cannot be solved by cloud compute. Confirm delivery and credentials; monitor failures.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
