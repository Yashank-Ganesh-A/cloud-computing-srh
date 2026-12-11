# Session 03 — Shipment Reliability Metrics

**Student:** Yashank Akula
**Launch Customer:** Alpine Outdoor
**Shipper ID:** SHP01
**Transport Mode:** OCEAN

## 1. Customer Requirements

- Freshness target: 15 minutes
- Reliability target: 55% on-time shipments on every lane
- Monthly cloud budget (revised 11 December 2026): $40 (original Session 3 limit: $20)

A shipment is on time if it arrives no more than 24 hours after its planned arrival.

## 2. BigQuery Results

| Shipping Lane | Shipments | Average Delay (Hours) | On-Time Rate | Target | Status |
|---|---:|---:|---:|---:|---|
| CNNGB → DEHAM (Asia-North Europe) | 43 | 42.7 | 51.2% | 55% | FAIL |
| KRPUS → USLGB (Transpacific) | 36 | 38.3 | 52.8% | 55% | FAIL |
| NLRTM → USHOU (Transatlantic) | 41 | 50.0 | 58.5% | 55% | PASS |
| GBFXT → CNSHA (North Europe-Asia) | 36 | 47.7 | 72.2% | 55% | PASS |

Total shipments analyzed: 156.

## 3. Analysis

Two shipping lanes fail the 55% reliability target:

1. Ningbo to Hamburg: 51.2%, which is 3.8 percentage points below target.
2. Busan to Long Beach: 52.8%, which is 2.2 percentage points below target.

The Rotterdam to Houston and Felixstowe to Shanghai lanes meet the target.

## 4. Recommendations

- Prioritize monitoring the two underperforming lanes.
- Investigate which carriers serve these lanes and their delay performance.
- Keep operational shipment information within the 15-minute freshness target.
- Use scheduled analysis for historical reliability reports.
- Design cloud resources to stay within the revised $40 monthly budget.

## 5. Conclusion

Alpine Outdoor meets its on-time reliability target on two of four shipping lanes. Ningbo to Hamburg and Busan to Long Beach require further investigation and monitoring.

## 6. Session 10 - Verified Reliability Results

Verification date: December 10, 2026.
Source: BigQuery freight.bookings and freight.schedules.
Customer: SHP01 - Alpine Outdoor.
Transport mode: OCEAN.

| Shipping lane | Shipments | On time | Avg delay hours | Reliability | Status |
|---|---:|---:|---:|---:|---|
| CNNGB - DEHAM | 43 | 22 | 42.70 | 51.16% | FAIL |
| KRPUS - USLGB | 36 | 19 | 38.33 | 52.78% | FAIL |
| NLRTM - USHOU | 41 | 24 | 50.05 | 58.54% | PASS |
| GBFXT - CNSHA | 36 | 26 | 47.67 | 72.22% | PASS |

Total shipments: 156
On-time shipments: 91
Delayed shipments: 65
Overall reliability: 58.33%
Lanes meeting target: 2 out of 4

The latest query confirms the earlier Session 3 results.
The customer reliability requirement is not fully satisfied.

## 7. Production Readiness Assessment

The low-cost V1 proposal has a revised USD 24.00/month planning allocation, with USD 16.00 provisional headroom against the USD 40 cap; it is not proven. The historical expenditure was EUR 10.87 and does not represent a full production month. The old estimated USD 348.75 subtotal exceeds the **new** USD 40 cap by USD 308.75 before omitted service costs. The 25-shipper V2 redesign is separate (USD 15 average per shipper, USD 375 total); existing reliability results remain unchanged.


| Requirement | Target | Current result | Status |
|---|---|---|---|
| Reliability | 55% on every lane | 2 of 4 lanes pass | FAIL |
| Freshness | 15 minutes | Ocean freshness not verified | NOT VERIFIED |
| Monthly budget (revised) | USD 40 | USD 348.75 legacy infrastructure subtotal | OVER BUDGET |

The monitoring dashboard and email alert drill were successfully tested.
The normal air-event alert threshold is 10 minutes.
The temporary 3-minute alert triggered successfully and was cleared.

The air-event alert drill does not prove ocean shipment freshness.
The reliability query excludes shipments without recorded arrival times.
The production cost estimate excludes additional workload-dependent costs.

Further cost optimization and ocean freshness testing are required.
