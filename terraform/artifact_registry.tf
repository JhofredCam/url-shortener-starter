resource "google_artifact_registry_repository" "shortener" {
  project = var.project_id
  # Multirregión us: cubre us-central1 y evita el estado obsoleto de proyecto eliminado en us-central1-docker.pkg.dev para bim-gcp.
  location      = "us"
  repository_id = "shortener"
  description   = "Imágenes Docker del acortador de enlaces"
  format        = "DOCKER"

  depends_on = [google_project_service.apis["artifactregistry.googleapis.com"]]
}
