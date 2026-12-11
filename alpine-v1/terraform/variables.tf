variable "project_id" {
  description = "Google Cloud project ID. Billing must be enabled."
  type        = string
}

variable "region" {
  description = "Colocate the services and BigQuery dataset."
  type        = string
  default     = "europe-west3"
}

variable "worker_image" {
  description = "An existing immutable container image digest, built from alpine-v1/worker."
  type        = string
  validation {
    condition     = can(regex("@sha256:[0-9a-f]{64}$", var.worker_image))
    error_message = "Supply a pinned image digest ending in @sha256:<64 hex characters>."
  }
}

variable "archive_bucket_name" {
  description = "Globally unique Cloud Storage name; use an unused bucket name."
  type        = string
}

variable "dataset_id" {
  type    = string
  default = "alpine_v1"
}
