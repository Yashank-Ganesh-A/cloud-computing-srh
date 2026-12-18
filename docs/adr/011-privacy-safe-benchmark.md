# ADR 011: Privacy-safe market benchmark

## Status
Proposed — documented 18 December 2026 to consolidate the board design. Not deployed.

## Context
Requirement 6: daily lane benchmarking across shippers without revealing individual data.

## Options considered
Publish all lane aggregates (small groups can reveal data); no benchmark (misses product goal); restricted daily aggregates with suppression and privacy review.

## Decision
Phase two: propose daily aggregates, suppress cohorts under five distinct shippers, review differencing/inference risks, enforce tenant data boundaries and test before exposing.

## Consequences
USD 10/month benchmark planning allocation. Daily rather than real-time; suppressed groups lose detail. Threshold is not sufficient proof of privacy; validate with security review.

See [V2 architecture](../architecture/v2.md) and [cost allocation](../cost-estimate.md).
