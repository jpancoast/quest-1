
data "aws_security_group" "quest_alb" {
  filter {
    name   = "tag:Name"
    values = ["quest-alb"]
  }
}

data "aws_security_group" "quest_service" {
  filter {
    name   = "tag:Name"
    values = ["quest-service"]
  }
}

data "aws_vpc" "quest" {
  filter {
    name   = "tag:Name"
    values = ["quest-vpc"]
  }
}

data "aws_subnets" "private" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.quest.id]
  }

  filter {
    name   = "tag:Name"
    values = ["*-private-*"]
  }
}

data "aws_subnets" "public" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.quest.id]
  }

  filter {
    name   = "tag:Name"
    values = ["*-public-*"]
  }
}

data "aws_acm_certificate" "jpancoast_dev" {
  domain   = "jpancoast.dev"
  statuses = ["ISSUED"]
}
