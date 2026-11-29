provider "aws" {
  region  = var.region
  profile = "compnor"

  default_tags {
    tags = {
      Terraform = "true"
      Repo      = "git@github.com:jpancoast/quest-1.git"
      Path      = "iac/aws/security"
    }
  }
}

terraform {
  backend "s3" {
    bucket  = "jpancoast-rearc-quest"
    key     = "iac/aws/security"
    region  = "us-west-2"
    profile = "compnor"

    dynamodb_table = "terraform-locks"
    encrypt        = true
  }
}
