# Workshop 5 - Kafka on GKE

## 1. Topic Configuration

Verification date: 13 December 2026.

- Topic: ocean-events
- Partitions: 3
- Replication factor: 3
- Minimum in-sync replicas: 2
- Retention: 30 days
- Kafka brokers: freight-dual-0, freight-dual-1, freight-dual-2

All three partitions initially had three in-sync replicas.

## 2. Message Consumption and Partitioning

Successfully consumed 10 messages, followed by a sample
of 200 messages.

Shipment LIVE-SHP02-000025 had 10 observed events,
including BOOKED, GATE_IN, DELAYED, LOADED, DEPARTED,
ARRIVED, DISCHARGED and GATE_OUT.

All 10 events were assigned to partition 0.
Kafka uses the shipment ID as the message key, keeping
events for the same shipment in the same partition.
This preserves their order within that partition.

## 3. Consumer Groups and Lag

The ops-dashboard consumer group consumed 50 messages.
The exec-report consumer group consumed 20 messages.

Initial ops-dashboard results:

| Partition | Current offset | Log-end offset | Lag |
|---|---:|---:|---:|
| 0 | 50 | 43868 | 43818 |
| 1 | 0 | 44383 | 44383 |
| 2 | 0 | 43625 | 43625 |
| Total | 50 | 131876 | 131826 |

The total lag subsequently increased to 131881,
an increase of 55 messages while the consumer was stopped.

Both consumer groups maintained independent offsets.

| Consumer group | Committed offsets total | Lag |
|---|---:|---:|
| ops-dashboard | 50 | 131992 |
| exec-report | 20 | 132022 |

## 4. Broker Failure Experiment

The following command simulated a broker failure:

    kubectl -n kafka delete pod freight-dual-1 --wait=false

Actual topic description during the failure:

    Topic: ocean-events
    PartitionCount: 3
    ReplicationFactor: 3
    Configs: min.insync.replicas=2,retention.ms=2592000000

    Partition: 0 Leader: 2 Replicas: 2,0,1 Isr: 0,2
    Partition: 1 Leader: 0 Replicas: 0,1,2 Isr: 0,2
    Partition: 2 Leader: 2 Replicas: 1,2,0 Isr: 0,2

Kafka elected new partition leaders and maintained two
in-sync replicas, satisfying the configured minimum.
The producer subsequently reported successful message
production, and Strimzi recreated the failed broker.
Uninterrupted production throughout the failure was
not independently measured.

Producer log evidence:

    kafka sink: 7220 events sent to ocean-events
    kafka sink: 7240 events sent to ocean-events
    kafka sink: 7260 events sent to ocean-events
    kafka sink: 7280 events sent to ocean-events
    kafka sink: 7300 events sent to ocean-events

After recovery, all three brokers were Running and Ready.

Recovered topic description:

    Partition: 0 Leader: 2 Replicas: 2,0,1 Isr: 0,1,2
    Partition: 1 Leader: 0 Replicas: 0,1,2 Isr: 0,1,2
    Partition: 2 Leader: 1 Replicas: 1,2,0 Isr: 0,1,2

## 5. Offset Reset and Replay

Consumer group: ops-dashboard

Actual consumer group description before reset:

| Partition | Current offset | Log-end offset | Lag |
|---|---:|---:|---:|
| 0 | 50 | 46282 | 46232 |
| 1 | 0 | 46726 | 46726 |
| 2 | 0 | 46059 | 46059 |
| Total | 50 | 139067 | 139017 |

Executed offset reset using:

    --reset-offsets --to-earliest --execute

Actual consumer group description after reset:

| Partition | Current offset | Log-end offset | Lag |
|---|---:|---:|---:|
| 0 | 0 | 46312 | 46312 |
| 1 | 0 | 46754 | 46754 |
| 2 | 0 | 46102 | 46102 |
| Total | 0 | 139168 | 139168 |

All offsets were successfully reset to zero, enabling
historical replay without deleting stored messages.

A time-based reset was also executed:

    --reset-offsets --by-duration PT10M --execute

| Partition | New offset |
|---|---:|
| 0 | 45962 |
| 1 | 46295 |
| 2 | 45768 |

This demonstrated repositioning the consumer group
to replay recent events rather than the entire history.

## 6. Resource Cleanup and Budget Protection

The ocean producer was scaled to zero replicas.

Terraform was applied with node_count=0.

    Apply complete! Resources: 0 added, 1 changed, 0 destroyed.

Shutdown verification:

    kubectl get nodes
    No resources found

    gcloud compute instances list
    Listed 0 items.

The GKE cluster and Kafka persistent storage were retained.
No active worker nodes or Compute Engine instances remained.

The monthly Google Cloud budget alert is EUR 40.
This is an alert threshold, not a hard spending cap.
Retained storage may continue to incur charges.

## 7. Conclusion

The Kafka experiments demonstrated partition ordering,
independent consumer groups, consumer lag, broker failure
recovery and offset management.

The planned live experiments and resource cleanup were
completed on 13 December 2026.
