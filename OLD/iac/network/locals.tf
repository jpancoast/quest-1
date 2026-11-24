
locals {
  private_subnet_cidrs = [
    for element in module.subnet_addrs.networks : element.cidr_block if strcontains(element.name, "private")
  ]

  public_subnet_cidrs = [
    for element in module.subnet_addrs.networks : element.cidr_block if strcontains(element.name, "public")
  ]

  az_names = slice(data.aws_availability_zones.available.names, 0, var.num_azs_to_use)

  subnets_to_create = flatten([
    for type in ["private", "public"] : [
      for az_name in local.az_names : {
        name     = join("-", [az_name, type])
        new_bits = 8
      }
    ]
  ])
}


#    {
#      name     = "foo"
#      new_bits = 8
#    },
