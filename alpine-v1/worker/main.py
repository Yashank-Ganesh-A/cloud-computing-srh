"""Five-minute Pub/Sub micro-batch -> GCS archive -> BigQuery load job.

At-least-once delivery: acknowledge only after a successful BigQuery load.
Repeated event IDs are collapsed by the BigQuery events_deduplicated view.
"""
import hashlib
import json
import logging
import os
import uuid
from datetime import datetime, timezone

from google.api_core.exceptions import Conflict
from google.cloud import bigquery, pubsub_v1, storage

from normalize import normalize_event

logging.basicConfig(level=logging.INFO, format="%(levelname)s %(message)s")
LOG = logging.getLogger("alpine-v1")


def process():
    project = os.environ["PROJECT_ID"]
    subscription = os.environ["SUBSCRIPTION_ID"]
    bucket_name = os.environ["RAW_BUCKET"]
    table_id = os.environ["BIGQUERY_TABLE"]
    limit = min(1000, max(1, int(os.environ.get("MAX_MESSAGES", "1000"))))
    path = f"projects/{project}/subscriptions/{subscription}"

    subscriber = pubsub_v1.SubscriberClient()
    try:
        messages = subscriber.pull(
            request={"subscription": path, "max_messages": limit},
            timeout=30,
        ).received_messages
        if not messages:
            LOG.info("No messages; no storage or BigQuery operation required")
            return

        accepted, discarded, raw_lines, normalized = [], [], [], []
        now = datetime.now(timezone.utc).isoformat()
        for received in messages:
            try:
                payload = received.message.data.decode("utf-8")
                event = json.loads(payload)
                pub_time = received.message.publish_time.ToDatetime(timezone.utc).isoformat()
                row = normalize_event(event, pub_time, now)
            except (UnicodeDecodeError, json.JSONDecodeError, ValueError, TypeError) as exc:
                # Leave malformed messages unacknowledged for Pub/Sub dead lettering.
                LOG.warning("Invalid event left for retry/dead-letter: %s", exc)
                continue
            if row is None:
                # A shared or misconfigured publisher might send another shipper or air event.
                discarded.append(received.ack_id)
                continue
            accepted.append(received)
            raw_lines.append(payload)
            normalized.append(json.dumps(row, separators=(",", ":")))

        if accepted:
            storage_client = storage.Client(project=project)
            bucket = storage_client.bucket(bucket_name)
            key = datetime.now(timezone.utc).strftime("%Y/%m/%d/%H%M%S-") + uuid.uuid4().hex
            raw_path = f"raw/{key}.jsonl"
            normalized_path = f"staging/{key}.jsonl"

            # Raw GCS copy is written before any BigQuery transformation/load.
            bucket.blob(raw_path).upload_from_string(
                "\n".join(raw_lines) + "\n",
                content_type="application/x-ndjson",
                if_generation_match=0,
            )
            bucket.blob(normalized_path).upload_from_string(
                "\n".join(normalized) + "\n",
                content_type="application/x-ndjson",
                if_generation_match=0,
            )

            # Stable per-batch job ID makes exact retries idempotent at the load-job level.
            ids = ",".join(sorted(m.message.message_id for m in accepted))
            job_id = "alpine_" + hashlib.sha256(ids.encode()).hexdigest()[:40]
            client = bigquery.Client(project=project)
            config = bigquery.LoadJobConfig(
                source_format=bigquery.SourceFormat.NEWLINE_DELIMITED_JSON,
                write_disposition=bigquery.WriteDisposition.WRITE_APPEND,
            )
            try:
                job = client.load_table_from_uri(
                    f"gs://{bucket_name}/{normalized_path}",
                    table_id,
                    job_config=config,
                    job_id=job_id,
                    location=os.environ.get("BIGQUERY_LOCATION", "europe-west3"),
                )
            except Conflict:
                job = client.get_job(job_id, location=os.environ.get("BIGQUERY_LOCATION", "europe-west3"))
            job.result(timeout=240)  # Failure means do NOT acknowledge accepted messages.
            discarded.extend(item.ack_id for item in accepted)
            LOG.info("Loaded %d Alpine ocean updates in BigQuery", len(accepted))

        if discarded:
            subscriber.acknowledge(request={"subscription": path, "ack_ids": discarded})
        LOG.info("Acknowledged %d messages; invalid messages remain for DLQ", len(discarded))
    finally:
        subscriber.close()


if __name__ == "__main__":
    process()
