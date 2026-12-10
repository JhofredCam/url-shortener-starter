data "google_project" "acortador" {
  project_id = var.project_id
}

resource "google_billing_budget" "acortador" {
  provider        = google.billing
  billing_account = data.google_project.acortador.billing_account
  display_name    = "bim-gcp mensual (10.000 COP)"

  budget_filter {
    projects        = ["projects/${data.google_project.acortador.number}"]
    calendar_period = "MONTH"
  }

  amount {
    specified_amount {
      currency_code = "COP"
      units         = "10000"
    }
  }

  threshold_rules {
    threshold_percent = 0.5
  }

  threshold_rules {
    threshold_percent = 0.8
  }

  threshold_rules {
    threshold_percent = 1.0
  }

  depends_on = [google_project_service.apis["billingbudgets.googleapis.com"]]
}
