# Alpine V1 Deployment and Test Results

Date: 14 December 2026

## Deployment
- Terraform: 27 managed resources deployed.
- Python normalization tests: 6/6 passed.
- Worker timestamp conversion error corrected.
- Corrected Docker image built and deployed.
- Cloud Run execution: alpine-v1-microbatch-nztfp.
- Pub/Sub, BigQuery and GCS integration verified.

## Freshness Test

| Origin | Destination | Events | Visibility seconds |
|---|---|---:|---:|
| CNNGB | DEHAM | 1 | 27 |
| GBFXT | CNSHA | 1 | 26 |
| KRPUS | USLGB | 1 | 28 |
| NLRTM | USHOU | 1 | 29 |

Average: 27.5 seconds.
Maximum: 29 seconds.
Target: 900 seconds.
Result: PASS for this manual synthetic test.

Raw and staging JSONL files verified in GCS.

## Cost and Reliability
- Monthly customer budget: USD 40.
- Estimated monthly cost: USD 24.
- Estimated headroom: USD 16.
- Historical reliability: 2 of 4 lanes meet 55%.
- Scheduler remains paused to control costs.

## Limitations
Sustained freshness, production throughput, duplicate
handling, dead-letter processing and actual monthly
cost require further validation.
