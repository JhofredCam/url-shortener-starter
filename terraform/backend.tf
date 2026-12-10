# State remoto en Cloud Storage.
# El bucket se crea A MANO antes del primer init (paso manual 2 del README) y debe ser privado.
# El nombre del bucket no se escribe aquí: se pasa al inicializar, así no queda atado al código:
#
#   terraform init -backend-config="bucket=NOMBRE_DEL_BUCKET"

terraform {
  backend "gcs" {
    prefix = "terraform/state"
  }
}
