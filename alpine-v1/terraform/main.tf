locals {
  name = "alpine-v1"
}

resource "google_project_service" "apis" {
  for_each = toset([
    "run.googleapis.com",
    "cloudscheduler.googleapis.com",
    "pubsub.googleapis.com",
    "storage.googleapis.com",
    "bigquery.googleapis.com",
    "iam.googleapis.com",
    "artifactregistry.googleapis.com",
  ])
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

data "google_project" "current" {
  project_id = var.project_id
}

resource "google_service_account" "worker" {
  account_id   = "alpine-v1-worker"
  display_name = "Alpine Outdoor microbatch worker"
  depends_on   = [google_project_service.apis]
}

resource "google_service_account" "scheduler" {
  account_id   = "alpine-v1-scheduler"
  display_name = "Alpine Outdoor Cloud Scheduler caller"
  depends_on   = [google_project_service.apis]
}

resource "google_storage_bucket" "archive" {
  name                        = var.archive_bucket_name
  location                    = var.region
  storage_class               = "STANDARD"
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"
  force_destroy               = false
  depends_on                  = [google_project_service.apis]

  lifecycle_rule {
    condition {
      age            = 30
      matches_prefix = ["raw/"]
    }
    action { type = "Delete" }
  }
  lifecycle_rule {
    condition {
      age            = 2
      matches_prefix = ["staging/"]
    }
    action { type = "Delete" }
  }
}

resource "google_storage_bucket_iam_member" "worker_archive" {
  bucket = google_storage_bucket.archive.name
  role   = "roles/storage.objectCreator"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_pubsub_topic" "ocean" {
  name       = "alpine-v1-ocean-events"
  depends_on = [google_project_service.apis]
}

resource "google_pubsub_topic" "dead_letter" {
  name       = "alpine-v1-dead-letter"
  depends_on = [google_project_service.apis]
}

resource "google_pubsub_subscription" "ocean" {
  name                       = "alpine-v1-ocean-batch"
  topic                      = google_pubsub_topic.ocean.id
  ack_deadline_seconds       = 600
  message_retention_duration = "604800s"
  expiration_policy { ttl = "" }
  dead_letter_policy {
    dead_letter_topic     = google_pubsub_topic.dead_letter.id
    max_delivery_attempts = 10
  }
  retry_policy {
    minimum_backoff = "10s"
    maximum_backoff = "60s"
  }
}

# Pub/Sub service agent must be allowed to forward failed messages to DLQ.
resource "google_pubsub_topic_iam_member" "dead_letter_publisher" {
  topic  = google_pubsub_topic.dead_letter.name
  role   = "roles/pubsub.publisher"
  member = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

resource "google_pubsub_subscription_iam_member" "dead_letter_ack" {
  subscription = google_pubsub_subscription.ocean.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:service-${data.google_project.current.number}@gcp-sa-pubsub.iam.gserviceaccount.com"
}

resource "google_pubsub_subscription_iam_member" "worker_subscriber" {
  subscription = google_pubsub_subscription.ocean.name
  role         = "roles/pubsub.subscriber"
  member       = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_bigquery_dataset" "alpine" {
  dataset_id                 = var.dataset_id
  location                   = var.region
  delete_contents_on_destroy = false
  depends_on                 = [google_project_service.apis]
}

resource "google_bigquery_table" "events" {
  dataset_id          = google_bigquery_dataset.alpine.dataset_id
  table_id            = "ocean_events"
  deletion_protection = true
  time_partitioning {
    type  = "DAY"
    field = "event_time"
  }
  clustering = ["shipper_id", "origin", "destination"]
  schema = jsonencode([
    { name = "event_id", type = "STRING", mode = "REQUIRED" },
    { name = "shipment_id", type = "STRING", mode = "REQUIRED" },
    { name = "shipper_id", type = "STRING", mode = "REQUIRED" },
    { name = "mode", type = "STRING", mode = "REQUIRED" },
    { name = "event_type", type = "STRING", mode = "REQUIRED" },
    { name = "event_time", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "published_at", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "ingested_at", type = "TIMESTAMP", mode = "REQUIRED" },
    { name = "carrier_code", type = "STRING", mode = "REQUIRED" },
    { name = "origin", type = "STRING", mode = "REQUIRED" },
    { name = "destination", type = "STRING", mode = "REQUIRED" },
    { name = "trade_lane", type = "STRING", mode = "NULLABLE" }
  ])
}

resource "google_bigquery_table" "deduplicated" {
  dataset_id = google_bigquery_dataset.alpine.dataset_id
  table_id   = "events_deduplicated"
  view {
    query          = <<-SQL
      SELECT * EXCEPT(row_num)
      FROM (
        SELECT *, ROW_NUMBER() OVER (PARTITION BY event_id ORDER BY ingested_at DESC) row_num
        FROM `${var.project_id}.${google_bigquery_dataset.alpine.dataset_id}.${google_bigquery_table.events.table_id}`
        WHERE shipper_id = 'SHP01' AND mode = 'OCEAN'
      )
      WHERE row_num = 1
    SQL
    use_legacy_sql = false
  }
}

resource "google_bigquery_dataset_iam_member" "worker_writer" {
  dataset_id = google_bigquery_dataset.alpine.dataset_id
  role       = "roles/bigquery.dataEditor"
  member     = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_project_iam_member" "worker_job_user" {
  project = var.project_id
  role    = "roles/bigquery.jobUser"
  member  = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_cloud_run_v2_job" "worker" {
  name     = "alpine-v1-microbatch"
  location = var.region
  depends_on = [
    google_project_service.apis,
    google_bigquery_table.events,
    google_bigquery_dataset_iam_member.worker_writer,
    google_project_iam_member.worker_job_user,
    google_storage_bucket_iam_member.worker_archive,
    google_storage_bucket_iam_member.worker_archive_reader,
    google_pubsub_subscription_iam_member.worker_subscriber,
    google_pubsub_topic_iam_member.dead_letter_publisher,
  ]
  template {
    template {
      service_account = google_service_account.worker.email
      max_retries     = 0
      timeout         = "600s"
      containers {
        image = var.worker_image
        resources {
          limits = {
            cpu    = "1"
            memory = "512Mi"
          }
        }
        env {
          name  = "PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "SUBSCRIPTION_ID"
          value = google_pubsub_subscription.ocean.name
        }
        env {
          name  = "RAW_BUCKET"
          value = google_storage_bucket.archive.name
        }
        env {
          name  = "BIGQUERY_TABLE"
          value = "${var.project_id}.${google_bigquery_dataset.alpine.dataset_id}.${google_bigquery_table.events.table_id}"
        }
        env {
          name  = "BIGQUERY_LOCATION"
          value = var.region
        }
        env {
          name  = "MAX_MESSAGES"
          value = "1000"
        }
      }
    }
  }
}

resource "google_cloud_run_v2_job_iam_member" "scheduler_invoker" {
  name     = google_cloud_run_v2_job.worker.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "serviceAccount:${google_service_account.scheduler.email}"
}

resource "google_cloud_scheduler_job" "microbatch" {
  name        = "alpine-v1-every-five-minutes"
  region      = var.region
  schedule    = "*/5 * * * *"
  time_zone   = "Etc/UTC"
  description = "Alpine Outdoor ocean batch; verify freshness and backlog alerts before go-live."
  paused      = true # Avoid incurring charges on terraform apply; unpause only after validation.
  http_target {
    http_method = "POST"
    uri         = "https://run.googleapis.com/v2/projects/${var.project_id}/locations/${var.region}/jobs/${google_cloud_run_v2_job.worker.name}:run"
    oauth_token {
      service_account_email = google_service_account.scheduler.email
      scope                 = "https://www.googleapis.com/auth/cloud-platform"
    }
  }
  depends_on = [google_cloud_run_v2_job_iam_member.scheduler_invoker]
}

resource "google_storage_bucket_iam_member" "worker_archive_reader" {
  bucket = google_storage_bucket.archive.name
  role   = "roles/storage.objectViewer"
  member = "serviceAccount:${google_service_account.worker.email}"
}

resource "google_pubsub_subscription" "dead_letter" {
  name                       = "alpine-v1-dead-letter-review"
  topic                      = google_pubsub_topic.dead_letter.id
  message_retention_duration = "604800s"

  expiration_policy {
    ttl = ""
  }
}
