# PostgreSQL en Cloud SQL.
#
# Conexión: el backend (Cloud Run) entra por el socket Unix de Cloud SQL,
# DB_HOST = /cloudsql/<connection_name>. La instancia tiene IP pública pero SIN redes autorizadas,
# así que nadie puede conectarse directo por IP: solo quien use el conector con roles/cloudsql.client.

# Sufijo aleatorio: Google no deja reutilizar el nombre de una instancia borrada durante varios días,
# y sin esto un destroy + apply de prueba fallaría.
resource "random_id" "db_suffix" {
  byte_length = 3
}

resource "google_sql_database_instance" "main" {
  name                = "shortener-db-${random_id.db_suffix.hex}"
  database_version    = "POSTGRES_15"
  region              = var.region
  deletion_protection = false # para poder hacer terraform destroy

  settings {
    tier              = var.db_tier
    edition           = "ENTERPRISE"
    availability_type = "ZONAL"
    disk_size         = 10
    disk_autoresize   = false

    ip_configuration {
      ipv4_enabled = true
      # Sin authorized_networks a propósito: no se aceptan conexiones directas por IP.
    }

    backup_configuration {
      enabled = false # es un ejercicio: ahorramos costo
    }
  }

  depends_on = [google_project_service.apis["sqladmin.googleapis.com"]]
}

resource "google_sql_database" "app" {
  name     = "shortener"
  instance = google_sql_database_instance.main.name
}

resource "google_sql_user" "app" {
  name                = "shortener"
  instance            = google_sql_database_instance.main.name
  password_wo         = ephemeral.google_secret_manager_secret_version.db_password.secret_data
  password_wo_version = tonumber(google_secret_manager_secret_version.db_password.version)
}
