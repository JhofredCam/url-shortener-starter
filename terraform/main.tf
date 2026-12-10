# APIs del proyecto. Una sola lista: agregar aquí cada API que se necesite
# (por ejemplo run.googleapis.com, artifactregistry.googleapis.com).
locals {
  apis = [
    "cloudresourcemanager.googleapis.com", # permisos IAM a nivel de proyecto
    "iam.googleapis.com",                  # service accounts
    "secretmanager.googleapis.com",        # Secret Manager
    "sqladmin.googleapis.com",             # Cloud SQL
  ]
}

resource "google_project_service" "apis" {
  for_each = toset(local.apis)

  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}
