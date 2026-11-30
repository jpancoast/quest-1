
output "zone_names" {
  value = local.zone_names
}

output "public_subnet_cidrs" {
  value = local.public_subnet_cidrs
}

output "private_subnet_cidrs" {
  value = local.private_subnet_cidrs
}

output "subnets_to_create" {
  value = local.subnets_to_create
}

output "module_subnet_addrs" {
  value = module.subnet_addrs
}

output "module_vpc" {
  value = module.vpc
}

output "module_cloud_router" {
  value = module.cloud_router
}
