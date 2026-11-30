#
#output "alb_sg" {
#  value = data.aws_security_group.quest_alb
#}
#
#output "service_sg" {
#  value = data.aws_security_group.quest_service
#}
#
#output "private_subnets" {
#  value = local.private_subnet_ids
#}
#
#output "public_subnets" {
#  value = local.public_subnet_ids
#}
#
#output "aws_acm_certificate_jpancoast_dev" {
#  value = data.aws_acm_certificate.jpancoast_dev
#}


output "container_address" {
  value = local.container_address
}
