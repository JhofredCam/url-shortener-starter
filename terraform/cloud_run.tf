locals {
  deploy_cloud_run = var.cloud_run_deployment != null
}

resource "google_cloud_run_v2_service" "backend" {
  count = local.deploy_cloud_run ? 1 : 0

  project              = var.project_id
  location             = var.region
  name                 = "shortener-backend"
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = false
  deletion_protection  = false

  scaling {
    min_instance_count = 0
    max_instance_count = 2
  }

  template {
    service_account       = google_service_account.backend.email
    execution_environment = "EXECUTION_ENVIRONMENT_GEN2"

    volumes {
      name = "cloudsql"

      cloud_sql_instance {
        instances = [google_sql_database_instance.main.connection_name]
      }
    }

    containers {
      image = "${google_artifact_registry_repository.shortener.registry_uri}/backend@${var.cloud_run_deployment.backend_image_digest}"

      ports {
        container_port = 8080
      }

      startup_probe {
        http_get {
          path = "/health"
          port = 8080
        }
      }

      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }

      env {
        name  = "DB_HOST"
        value = "/cloudsql/${google_sql_database_instance.main.connection_name}"
      }

      env {
        name  = "DB_NAME"
        value = google_sql_database.app.name
      }

      env {
        name  = "DB_USER"
        value = google_sql_user.app.name
      }

      env {
        name = "DB_PASSWORD"

        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.db_password.secret_id
            version = google_secret_manager_secret_version.db_password.version
          }
        }
      }

      env {
        name = "SHARED_SECRET"

        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.shared_secret.secret_id
            version = google_secret_manager_secret_version.shared_secret.version
          }
        }
      }
    }
  }

  depends_on = [
    google_project_service.apis["run.googleapis.com"],
    google_project_iam_member.backend_cloudsql_client,
    google_secret_manager_secret_iam_member.backend_db_password,
    google_secret_manager_secret_iam_member.backend_shared_secret,
  ]
}

resource "google_cloud_run_v2_service_iam_member" "frontend_invokes_backend" {
  count = local.deploy_cloud_run ? 1 : 0

  project  = google_cloud_run_v2_service.backend[0].project
  location = google_cloud_run_v2_service.backend[0].location
  name     = google_cloud_run_v2_service.backend[0].name
  role     = "roles/run.invoker"
  member   = google_service_account.frontend.member
}

resource "google_cloud_run_v2_service" "frontend" {
  count = local.deploy_cloud_run ? 1 : 0

  project              = var.project_id
  location             = var.region
  name                 = "shortener-frontend"
  ingress              = "INGRESS_TRAFFIC_ALL"
  invoker_iam_disabled = true
  deletion_protection  = false

  scaling {
    min_instance_count = 0
    max_instance_count = 2
  }

  template {
    service_account = google_service_account.frontend.email

    containers {
      image = "${google_artifact_registry_repository.shortener.registry_uri}/frontend@${var.cloud_run_deployment.frontend_image_digest}"

      ports {
        container_port = 8080
      }

      startup_probe {
        http_get {
          path = "/health"
          port = 8080
        }
      }

      env {
        name  = "BACKEND_URL"
        value = google_cloud_run_v2_service.backend[0].uri
      }

      env {
        name = "SHARED_SECRET"

        value_source {
          secret_key_ref {
            secret  = google_secret_manager_secret.shared_secret.secret_id
            version = google_secret_manager_secret_version.shared_secret.version
          }
        }
      }
    }
  }

  depends_on = [
    google_cloud_run_v2_service_iam_member.frontend_invokes_backend,
    google_secret_manager_secret_iam_member.frontend_shared_secret,
  ]
}
