# Session 2 notes

## Planned
TODO

## What we covered
_Added after the session from the recording._

## Questions from the room

## Student Workshop Verification

Verification date: 13 December 2026

### BigQuery tables

| Table | Expected rows | Actual rows |
|---|---:|---:|
| bookings | 1140 | 1140 |
| rates | 14136 | 14136 |
| rates_unpartitioned | 14136 | 14136 |
| schedules | 1261 | 1261 |

All four tables match the expected row counts.
Terraform configuration and partitioning were verified.

### Query efficiency

| Query | Estimated bytes scanned |
|---|---:|
| Unpartitioned, selected columns | 576228 |
| Partitioned, selected columns | 18588 |
| Unpartitioned, all columns | 1576784 |
| Partitioned, all columns | 50864 |

Partitioning reduces estimated data scanning by 96.77%.
Combining partitioning and column selection reduces it by 98.82%.

### Executive Question 1: October expenditure

| Trade lane | Total spend (USD) |
|---|---:|
| Asia-North Europe | 2728168.62 |
| Transatlantic | 2570552.11 |
| Transpacific | 2507620.44 |
| Asia-Europe | 1496974.96 |
| Asia-Mediterranean | 698134.23 |
| North Europe-Asia | 355246.04 |
| Middle East-Europe | 284223.00 |

Asia-North Europe has the highest expenditure.

### Executive Questions 2 and 3: Cost and reliability

| Carrier | Average spot rate (USD) | On-time percentage |
|---|---:|---:|
| Atlas Ocean | 2262.19 | 35.42% |
| Blue Crest Shipping | 2326.54 | 55.56% |
| Orion Sea Freight | 2404.25 | 57.78% |
| Northwind Lines | 2454.41 | 50.00% |
| Kestrel Maritime | 2502.63 | 54.76% |
| Horizon Container Line | 2644.35 | 75.56% |

Atlas Ocean is the cheapest carrier but has the lowest reliability.
Horizon Container Line is the most reliable but most expensive.
Blue Crest Shipping offers a reasonable balance between cost and reliability.

Rates cover October 2026 spot rates for 40HC on Asia-North Europe.
Reliability covers ocean sailings with known planned and actual arrivals
across all lanes. Arrival within 24 hours of the planned time is on time.

### Verification status

- All three executive SQL queries passed dry-run validation and execution.
- Expected table row counts confirmed.
- Partitioning and column selection benefits confirmed.
- Existing BigQuery data retained without reloading.
- Optional stretch exercises were not reverified.
- Original raw CSV upload was not independently rechecked today.

