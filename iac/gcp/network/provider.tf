provider "google" {
  project = var.project_id
  region  = var.region

  # GCP label keys/values only allow lowercase letters, digits, '_' and '-',
  # so the repo URL / path can't be stored verbatim like the AWS tags.
  default_labels = {
    terraform = "true"
    repo      = "quest-1"
    path      = "iac-gcp-network"
  }
}

terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0"
    }
  }

  # Partial config: supply the bucket at init time, e.g.
  #   tofu init -backend-config="bucket=<gcs-state-bucket>"
  # GCS backends lock natively, so no equivalent of the DynamoDB lock table is needed.
  backend "gcs" {
    prefix = "iac/gcp/network"
  }
}
