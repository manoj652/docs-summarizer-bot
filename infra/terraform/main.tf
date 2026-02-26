terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

variable "project_id" {
  description = "GCP Project ID"
  type        = string
}

variable "region" {
  description = "GCP Region"
  type        = string
  default     = "us-central1"
}

# Enable APIs
resource "google_project_service" "apis" {
  for_each = toset([
    "run.googleapis.com",
    "artifactregistry.googleapis.com",
    "aiplatform.googleapis.com",
    "storage.googleapis.com",
    "bigquery.googleapis.com",
  ])
  project = var.project_id
  service = each.value
  disable_on_destroy = false
}

# Cloud Storage Bucket
resource "google_storage_bucket" "documents" {
  project       = var.project_id
  name          = "docs-summarizer-${var.project_id}"
  location      = var.region
  storage_class = "STANDARD"
}

# BigQuery Dataset
resource "google_bigquery_dataset" "analytics" {
  project    = var.project_id
  dataset_id = "docs_summarizer"
  friendly_name = "Docs Summarizer Analytics"
  description = "Analytics for document summarization usage"
  location   = var.region
}

# Artifact Registry
resource "google_artifact_registry_repository" "docs_summarizer {
  project  = var.project_id
  location = var.region
  repository_id = "docs-summarizer-bot"
  description = "Docker repository for Docs Summarizer Bot"
  format        = "DOCKER"
}

# Cloud Run Service
resource "google_cloudrun_service" "docs_summarizer {
  project  = var.project_id
  location = var.region
  name     = "docs-summarizer-bot"

  template {
    spec {
      containers {
        image = "us-central1-docker.pkg.dev/${var.project_id}/docs-summarizer-bot/docs-summarizer-bot:latest"
        env {
          name  = "GCP_PROJECT_ID"
          value = var.project_id
        }
        env {
          name  = "GCS_BUCKET_NAME"
          value = google_storage_bucket.documents.name
        }
      }
    }
  }

  traffic {
    percent         = 100
    latest_revision = true
  }
}

data "google_iam_policy" "noauth" {
  binding {
    role = "roles/run.invoker"
    members = ["allUsers"]
  }
}

resource "google_cloudrun_service_iam_policy" "noauth" {
  location    = google_cloudrun_service.docs_summarizer.location
  project     = google_cloudrun_service.docs_summarizer.project
  service     = google_cloudrun_service.docs_summarizer.name
  policy_data = data.google_iam_policy.noauth.policy_data
}

output "service_url" {
  value = google_cloudrun_service.docs_summarizer.status[0].url
}
