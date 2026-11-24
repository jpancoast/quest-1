provider "aws" {
  region  = var.region
  profile = "compnor"
}

terraform {
  backend "s3" {
    bucket  = "jpancoast-rearc-quest"
    key     = "iac/aws/network"
    region  = "us-west-2"
    profile = "compnor"

    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
