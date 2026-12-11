output "topic" { value = google_pubsub_topic.ocean.id }
output "subscription" { value = google_pubsub_subscription.ocean.id }
output "archive_bucket" { value = google_storage_bucket.archive.name }
output "table" { value = "${var.project_id}.${var.dataset_id}.ocean_events" }
output "worker_job" { value = google_cloud_run_v2_job.worker.name }
output "scheduler_job" { value = google_cloud_scheduler_job.microbatch.name }
