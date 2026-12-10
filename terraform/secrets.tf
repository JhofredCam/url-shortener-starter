# Secretos de la aplicación.
#
# Los valores efímeros se escriben en Secret Manager sin guardarse en el estado.

ephemeral "random_password" "db" {
  length  = 32
  special = false
}

ephemeral "random_password" "shared" {
  length  = 32
  special = false
}

# --- Contraseña de la base de datos (env DB_PASSWORD del backend) ---

resource "google_secret_manager_secret" "db_password" {
  secret_id = "shortener-db-password"

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis["secretmanager.googleapis.com"]]
}

resource "google_secret_manager_secret_version" "db_password" {
  secret                 = google_secret_manager_secret.db_password.id
  secret_data_wo         = ephemeral.random_password.db.result
  secret_data_wo_version = 1
}

# El usuario de PostgreSQL reutiliza la versión almacenada si un apply se reintenta.
ephemeral "google_secret_manager_secret_version" "db_password" {
  secret  = google_secret_manager_secret.db_password.secret_id
  version = google_secret_manager_secret_version.db_password.version
}

# --- Secreto compartido frontend <-> backend (env SHARED_SECRET de ambos) ---

resource "google_secret_manager_secret" "shared_secret" {
  secret_id = "shortener-shared-secret"

  replication {
    auto {}
  }

  depends_on = [google_project_service.apis["secretmanager.googleapis.com"]]
}

resource "google_secret_manager_secret_version" "shared_secret" {
  secret                 = google_secret_manager_secret.shared_secret.id
  secret_data_wo         = ephemeral.random_password.shared.result
  secret_data_wo_version = 1
}
