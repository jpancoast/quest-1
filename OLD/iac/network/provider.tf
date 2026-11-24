provider "aws" {
  region = var.region
}

terraform {
  backend "s3" {
    bucket = "jpancoast-rearc-quest"
    key    = "iac/network"
    region = "us-west-2"

    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
