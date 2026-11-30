
locals {
  # GCP subnets are regional (they span every zone in the region), so unlike
  # AWS we need one public and one private subnet, not one per AZ.
  subnets_to_create = [
    for type in ["private", "public"] : {
      name     = join("-", [var.vpc_name, var.region, type])
      new_bits = 8
    }
  ]

  private_subnet_cidrs = [
    for element in module.subnet_addrs.networks : element.cidr_block if strcontains(element.name, "private")
  ]

  public_subnet_cidrs = [
    for element in module.subnet_addrs.networks : element.cidr_block if strcontains(element.name, "public")
  ]

  zone_names = slice(sort(data.google_compute_zones.available.names), 0, var.num_zones_to_use)

  # GCP has no public/private subnet distinction. "Public" means instances may
  # get external IPs (default internet gateway route); "private" means they
  # don't, and they reach Google APIs via Private Google Access and, when
  # enabled, the internet via Cloud NAT.
  subnets = [
    for element in module.subnet_addrs.networks : {
      subnet_name           = element.name
      subnet_ip             = element.cidr_block
      subnet_region         = var.region
      subnet_private_access = strcontains(element.name, "private") ? "true" : "false"
    }
  ]

  private_subnet_name = one([for s in local.subnets : s.subnet_name if strcontains(s.subnet_name, "private")])
}
