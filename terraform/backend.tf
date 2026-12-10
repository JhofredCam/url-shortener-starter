terraform {
  backend "gcs" {
    bucket = "bim-gcp-tfstate"
    prefix = "shortener"
  }
}
