
data "aws_vpc" "quest" {
  filter {
    name   = "tag:Name"
    values = ["quest-vpc"]
  }
}
