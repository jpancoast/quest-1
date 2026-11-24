
variable "region" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "enable_nat_gateway" {
  type = bool
}

variable "single_nat_gateway" {
  type = bool
}

variable "one_nat_gateway_per_az" {
  type = bool
}

# Probably use this + a local to get the AZ names
# Actually, a Datasource!
#variable "azs" {
#  type = list(string)
#}

variable "num_azs_to_use" {
  type = number
}
