# terraform/

Aquí va **todo** el Terraform de tu proyecto: la infraestructura que decidas montar para desplegar el
frontend, el backend y lo que necesiten.

Si un recurso no está en esta carpeta, no cuenta. Los únicos pasos manuales permitidos están listados en la
sección 4 del `README.md` principal.

## Inicialización y despliegue

Usa Terraform 1.11 o superior. Desde la raíz del repositorio, ejecuta `terraform -chdir=terraform init`
para usar el estado remoto `gs://bim-gcp-tfstate/shortener/default.tfstate`.

Sin `cloud_run_deployment`, el plan incluye la infraestructura compartida y de datos, como Artifact Registry,
las cuentas de servicio, Cloud SQL y Secret Manager. Revisa el plan antes de aplicar, especialmente si va a crear Cloud SQL.

Para activar Cloud Run, define `cloud_run_deployment` en `cloud_run.auto.tfvars.json` dentro de esta carpeta.
Sus campos `frontend_image_digest` y `backend_image_digest` reciben los digests completos `sha256:…` de
las imágenes `frontend` y `backend` publicadas en el repositorio `shortener`. Conserva ese archivo con el
despliegue para que los próximos planes usen los mismos digests.

Cloud Run toma la conexión, la base, el usuario y las versiones de los secretos directamente de los
recursos de datos y espera sus permisos IAM. La imagen del frontend debe enviar el token de identidad
de Google con `BACKEND_URL` como audiencia, además de la cabecera `X-Shared-Secret`.

Desde la raíz del repositorio, revisa `terraform -chdir=terraform plan` antes de aplicar. Los outputs
`frontend_url` y `backend_url` aparecen cuando Terraform crea ambos servicios.

Para recrear toda la infraestructura desde cero tras un `terraform destroy` (cuando Artifact Registry aún no tiene imágenes):

1. Aplica primero la base compartida sin Cloud Run: `terraform -chdir=terraform apply -var="cloud_run_deployment=null"`.
2. Construye y publica las imágenes `linux/amd64` en el repositorio `shortener` (`us-docker.pkg.dev/<project_id>/shortener/{backend,frontend}`).
3. Actualiza los digests `sha256:…` en `cloud_run.auto.tfvars.json` y ejecuta `terraform -chdir=terraform apply`.
