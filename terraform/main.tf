terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 4.0"
    }
  }
}

# Configurazione del provider Google Cloud
provider "google" {
  project = var.project_id
  region  = var.region
}

# Abilita le API necessarie
resource "google_project_service" "cloudfunctions" {
  service = "cloudfunctions.googleapis.com"
}

resource "google_project_service" "cloudbuild" {
  service = "cloudbuild.googleapis.com"
}

resource "google_project_service" "artifactregistry" {
  service = "artifactregistry.googleapis.com"
}

# Cloud Function
resource "google_cloudfunctions2_function" "ai_receptionist" {
  name        = var.function_name
  location    = var.region
  description = "AI Receptionist Echo Function for Retell AI"

  build_config {
    runtime     = var.runtime
    entry_point = var.entry_point
    source {
      storage_source {
        bucket = google_storage_bucket.source.name
        object = google_storage_bucket_object.source.name
      }
    }
  }

  service_config {
    max_instance_count = var.max_instances
    available_memory   = var.memory
    timeout_seconds    = var.timeout
    environment_variables = {
      ENVIRONMENT = "production"
      LOG_LEVEL   = "INFO"
    }
  }

  depends_on = [
    google_project_service.cloudfunctions,
    google_project_service.cloudbuild,
    google_project_service.artifactregistry
  ]
}

# HTTP Trigger
resource "google_cloudfunctions2_function_iam_member" "invoker" {
  project        = google_cloudfunctions2_function.ai_receptionist.project
  location       = google_cloudfunctions2_function.ai_receptionist.location
  cloud_function = google_cloudfunctions2_function.ai_receptionist.name
  role           = "roles/cloudfunctions.invoker"
  member         = "allUsers" # Permette chiamate pubbliche
}

# Bucket per il codice sorgente
resource "google_storage_bucket" "source" {
  name     = "${var.project_id}-${var.function_name}-source"
  location = var.region
  uniform_bucket_level_access = true
}

# Upload del codice sorgente
resource "google_storage_bucket_object" "source" {
  name   = "function-source-${data.archive_file.source.output_md5}.zip"
  bucket = google_storage_bucket.source.name
  source = data.archive_file.source.output_path
}

# Archivia il codice sorgente
data "archive_file" "source" {
  type        = "zip"
  source_dir  = var.source_dir
  output_path = "${path.module}/function-source.zip"
}

# Output dell'URL della funzione
output "function_url" {
  value = google_cloudfunctions2_function.ai_receptionist.url
}

output "function_name" {
  value = google_cloudfunctions2_function.ai_receptionist.name
}
