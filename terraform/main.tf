locals {
  apis = [
    "artifactregistry.googleapis.com",
    "billingbudgets.googleapis.com",
    "cloudresourcemanager.googleapis.com", # permisos IAM a nivel de proyecto
    "iam.googleapis.com",                  # service accounts
    "run.googleapis.com",
    "secretmanager.googleapis.com", # Secret Manager
    "sqladmin.googleapis.com",      # Cloud SQL
  ]
}

resource "google_project_service" "apis" {
  for_each = toset(local.apis)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}
