resource "google_service_account" "frontend" {
  project      = var.project_id
  account_id   = "shortener-frontend"
  display_name = "Frontend del acortador de enlaces"

  depends_on = [google_project_service.apis["iam.googleapis.com"]]
}

resource "google_service_account" "backend" {
  project      = var.project_id
  account_id   = "shortener-backend"
  display_name = "Backend del acortador de enlaces"

  depends_on = [google_project_service.apis["iam.googleapis.com"]]
}
