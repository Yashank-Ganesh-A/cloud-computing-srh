# Week 3 – Freight Data Lakehouse

## 1. Lambda and Kappa Architecture

In Workshop 8, I implemented both Lambda and Kappa
architectures for freight carrier reliability analysis.

- Lambda uses batch processing and a separate streaming
  layer with Google Cloud Storage, Spark, Dataflow
  and BigQuery.
- Kappa uses a streaming pipeline and replays historical
  events through Kafka to calculate reliability.

Both approaches produced reliability results successfully.
The comparison showed that 12 out of 13 rows matched
(92.31%), with all 12 carrier-level rows matching.

## 2. Databricks Lakehouse

In Workshop 9, I used Databricks Free Edition and Delta
Lake to implement the medallion architecture.

- Bronze: Stores the original raw freight events.
- Silver: Cleans, validates and removes duplicate events.
- Gold: Calculates carrier reliability for business analysis.

The silver table contained 130,444 events. The gold
layer provides a third approach to calculating carrier
reliability alongside the batch and streaming approaches.

## 3. Delta Lake Time Travel

I intentionally overwrote the silver table, reducing
its size to 25,524 rows. Using Delta Lake history,
I identified version 2 and restored the original
130,444 rows successfully.

This demonstrates how Delta Lake supports data recovery,
version control and reliable data management.

## 4. Machine Learning

I prepared 16,538 ocean shipments, of which approximately
44% reported delays. I trained two logistic regression
models and tracked both experiments using MLflow.

| Model | Accuracy | Balanced Accuracy |
|---|---:|---:|
| Always on time baseline | 55.8% | 50.0% |
| Lane only | 55.8% | 50.0% |
| With carrier | 74.8% | 75.0% |

Adding the carrier feature improved test accuracy by
19 percentage points compared with the lane-only model.

The second model can help operations teams predict
shipment delays when the carrier is known. Shippers
could also compare candidate carriers before booking,
although further validation is necessary.

## 5. Recommendation for Alpine Outdoor (SHP01)

I recommend Kappa architecture for the operational
reliability dashboard because it avoids maintaining
separate batch and streaming processing logic.

BigQuery remains suitable for operational reporting
and business dashboards. Databricks Lakehouse can
complement BigQuery through historical analysis,
data quality management, time travel and machine learning.

For the customer's 15-minute freshness requirement
and revised $40 current-platform budget (originally $20), production costs and processing
latency must be validated before deployment.

## 6. Conclusion

This workshop demonstrated how a lakehouse combines
data engineering, analytics and machine learning.
Delta Lake provides reliable data management, while
MLflow supports model tracking and comparison.

## Deliverable

[Freight Lakehouse Notebook](freight-lakehouse.ipynb)
