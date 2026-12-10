variable "cloud_run_deployment" {
  description = "Digests de las imágenes para desplegar ambos servicios. Null mantiene Cloud Run pendiente."
  type = object({
    frontend_image_digest = string
    backend_image_digest  = string
  })
  default = null

  validation {
    condition = var.cloud_run_deployment == null ? true : alltrue([
      can(regex("^sha256:[0-9a-f]{64}$", var.cloud_run_deployment.frontend_image_digest)),
      can(regex("^sha256:[0-9a-f]{64}$", var.cloud_run_deployment.backend_image_digest)),
    ])
    error_message = "Indica los dos digests SHA-256 completos de las imágenes."
  }
}
