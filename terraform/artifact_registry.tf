resource "google_artifact_registry_repository" "shortener" {
  project       = var.project_id
  location      = var.region
  repository_id = "shortener"
  description   = "Imágenes Docker del acortador de enlaces"
  format        = "DOCKER"

  depends_on = [google_project_service.apis["artifactregistry.googleapis.com"]]
}
