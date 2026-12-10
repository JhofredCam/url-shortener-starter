# Conserva en el estado las APIs que se habilitaron antes de unificar la lista.
moved {
  from = google_project_service.artifact_registry
  to   = google_project_service.apis["artifactregistry.googleapis.com"]
}

moved {
  from = google_project_service.billing_budgets
  to   = google_project_service.apis["billingbudgets.googleapis.com"]
}

moved {
  from = google_project_service.iam
  to   = google_project_service.apis["iam.googleapis.com"]
}

moved {
  from = google_project_service.cloud_run
  to   = google_project_service.apis["run.googleapis.com"]
}
