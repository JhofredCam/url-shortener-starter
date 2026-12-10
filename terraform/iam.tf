# Identidades de ejecución y permisos.
#
# Regla: mínimo privilegio. Los permisos sobre secretos se dan POR SECRETO, no a todo el proyecto.
# Siempre *_iam_member: *_iam_policy y *_iam_binding reemplazan permisos existentes.

# --- Service accounts con las que corren los servicios de Cloud Run ---

resource "google_service_account" "backend" {
  account_id   = "shortener-backend-sa"
  display_name = "Backend del acortador"

  depends_on = [google_project_service.apis]
}

resource "google_service_account" "frontend" {
  account_id   = "shortener-frontend-sa"
  display_name = "Frontend del acortador"

  depends_on = [google_project_service.apis]
}

# --- Backend: lee los dos secretos y se conecta a Cloud SQL ---

resource "google_secret_manager_secret_iam_member" "backend_db_password" {
  secret_id = google_secret_manager_secret.db_password.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.backend.email}"
}

resource "google_secret_manager_secret_iam_member" "backend_shared_secret" {
  secret_id = google_secret_manager_secret.shared_secret.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.backend.email}"
}

resource "google_project_iam_member" "backend_cloudsql_client" {
  project = var.project_id
  role    = "roles/cloudsql.client"
  member  = "serviceAccount:${google_service_account.backend.email}"
}

# --- Frontend: SOLO el secreto compartido (no necesita la contraseña de la BD) ---

resource "google_secret_manager_secret_iam_member" "frontend_shared_secret" {
  secret_id = google_secret_manager_secret.shared_secret.id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${google_service_account.frontend.email}"
}

# --- Evaluador (README, sección 5): exactamente estos dos roles, ni uno más ---
# Nunca roles/owner, roles/editor ni roles/secretmanager.secretAccessor.

resource "google_project_iam_member" "evaluador" {
  for_each = toset([
    "roles/viewer",
    "roles/resourcemanager.projectDeleter",
  ])

  project = var.project_id
  role    = each.value
  member  = "user:vdrestrepot@unal.edu.co"

  depends_on = [google_project_service.apis]
}
