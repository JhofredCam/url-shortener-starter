# Secretos de la aplicación.
#
# Los valores NO los escribe nadie: los genera Terraform con random_password y se guardan en
# Secret Manager. Ojo: quedan también en el state, por eso el bucket del state debe ser privado.

resource "random_password" "db" {
  length  = 32
  special = false
}

resource "random_password" "shared" {
  length  = 32
  special = false
}

# --- Contraseña de la base de datos (env DB_PASSWORD del backend) ---

resource "google_secret_manager_secret" "db_password" {
  secret_id = "shortener-db-password"

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret_version" "db_password" {
  secret      = google_secret_manager_secret.db_password.id
  secret_data = random_password.db.result
}

# --- Secreto compartido frontend <-> backend (env SHARED_SECRET de ambos) ---

resource "google_secret_manager_secret" "shared_secret" {
  secret_id = "shortener-shared-secret"

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis]
}

resource "google_secret_manager_secret_version" "shared_secret" {
  secret      = google_secret_manager_secret.shared_secret.id
  secret_data = random_password.shared.result
}
