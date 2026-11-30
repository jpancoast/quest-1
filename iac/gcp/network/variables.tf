
variable "project_id" {
  type = string
}

variable "region" {
  type = string
}

variable "vpc_name" {
  type = string
}

variable "vpc_cidr" {
  type        = string
  description = "Supernet the subnet CIDRs are carved from. GCP VPCs have no CIDR of their own; only subnets do."
}

variable "enable_nat_gateway" {
  type = bool
}

variable "num_zones_to_use" {
  type        = number
  description = "Zones exposed for downstream stacks. GCP subnets are regional, so this does not change the subnet count."
}
