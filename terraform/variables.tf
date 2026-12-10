variable "project_id" {
  description = "ID del proyecto de Google Cloud donde se despliega todo."
  type        = string
  default     = "bim-gcp"
}

variable "region" {
  description = "Región única para todos los recursos (decisión común del equipo)."
  type        = string
  default     = "us-central1"
}

variable "db_tier" {
  description = "Tamaño de la instancia de Cloud SQL. db-f1-micro es el más barato."
  type        = string
  default     = "db-f1-micro"
}
