
module "subnet_addrs" {
  source = "hashicorp/subnets/cidr"

  base_cidr_block = var.vpc_cidr
  networks        = local.subnets_to_create
}

# Custom-mode VPC plus subnets. The module keeps the default 0.0.0.0/0 route
# to the internet gateway, the equivalent of the AWS IGW and public route table.
module "vpc" {
  source  = "terraform-google-modules/network/google"
  version = "~> 10.0"

  project_id   = var.project_id
  network_name = var.vpc_name
  routing_mode = "REGIONAL"

  subnets = local.subnets
}

# Equivalent of the AWS NAT gateway: a Cloud Router running Cloud NAT, which
# only translates traffic from the private subnet.
module "cloud_router" {
  source  = "terraform-google-modules/cloud-router/google"
  version = "~> 7.0"
  count   = var.enable_nat_gateway ? 1 : 0

  name    = "${var.vpc_name}-router"
  project = var.project_id
  region  = var.region
  network = module.vpc.network_self_link

  nats = [{
    name                               = "${var.vpc_name}-nat"
    source_subnetwork_ip_ranges_to_nat = "LIST_OF_SUBNETWORKS"
    subnetworks = [{
      name                    = module.vpc.subnets["${var.region}/${local.private_subnet_name}"].self_link
      source_ip_ranges_to_nat = ["ALL_IP_RANGES"]
    }]
  }]
}
