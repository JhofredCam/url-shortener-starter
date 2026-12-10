# Salidas para el resto del equipo. NUNCA poner aquí valores de secretos.

# --- Datos y secretos ---

output "db_instance_connection_name" {
  description = "Nombre de conexión de Cloud SQL (va en el volumen cloud_sql_instance de Cloud Run)."
  value       = google_sql_database_instance.main.connection_name
}

output "db_host" {
  description = "Valor de DB_HOST para el backend (socket Unix de Cloud SQL)."
  value       = "/cloudsql/${google_sql_database_instance.main.connection_name}"
}

output "db_name" {
  description = "Valor de DB_NAME para el backend."
  value       = google_sql_database.app.name
}

output "db_user" {
  description = "Valor de DB_USER para el backend."
  value       = google_sql_user.app.name
}

output "db_password_secret_id" {
  description = "Nombre del secreto con la contraseña de la BD (DB_PASSWORD). Es el nombre, no el valor."
  value       = google_secret_manager_secret.db_password.secret_id
}

output "shared_secret_secret_id" {
  description = "Nombre del secreto compartido (SHARED_SECRET). Es el nombre, no el valor."
  value       = google_secret_manager_secret.shared_secret.secret_id
}

output "backend_service_account" {
  description = "Service account con la que debe correr el backend."
  value       = google_service_account.backend.email
}

output "frontend_service_account" {
  description = "Service account con la que debe correr el frontend."
  value       = google_service_account.frontend.email
}

output "artifact_registry_url" {
  description = "Ruta del repositorio Docker del acortador."
  value       = google_artifact_registry_repository.shortener.registry_uri
}

output "frontend_url" {
  description = "URL HTTPS pública del frontend."
  value       = one(google_cloud_run_v2_service.frontend[*].uri)
}

output "backend_url" {
  description = "URL HTTPS del backend protegido por IAM."
  value       = one(google_cloud_run_v2_service.backend[*].uri)
}

output "frontend_service_name" {
  description = "Nombre del servicio Cloud Run del frontend."
  value       = one(google_cloud_run_v2_service.frontend[*].name)
}

output "backend_service_name" {
  description = "Nombre del servicio Cloud Run del backend."
  value       = one(google_cloud_run_v2_service.backend[*].name)
}
