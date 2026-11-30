output "container_address" {
  value = local.container_address
}

#
# aws_lb_target_group.quest_tg
#
output "target_group_arn" {
  value = aws_lb_target_group.quest_tg.arn
}

output "target_group_arn_suffix" {
  value = aws_lb_target_group.quest_tg.arn_suffix
}

output "target_group_name" {
  value = aws_lb_target_group.quest_tg.name
}

#
# aws_ecs_cluster.quest_cluster
#
output "ecs_cluster_id" {
  value = aws_ecs_cluster.quest_cluster.id
}

output "ecs_cluster_arn" {
  value = aws_ecs_cluster.quest_cluster.arn
}

output "ecs_cluster_name" {
  value = aws_ecs_cluster.quest_cluster.name
}

#
# aws_ecs_task_definition.quest_app
#
output "task_definition_arn" {
  value = aws_ecs_task_definition.quest_app.arn
}

output "task_definition_family" {
  value = aws_ecs_task_definition.quest_app.family
}

output "task_definition_revision" {
  value = aws_ecs_task_definition.quest_app.revision
}

#
# aws_ecs_service.quest_app
#
output "ecs_service_id" {
  value = aws_ecs_service.quest_app.id
}

output "ecs_service_name" {
  value = aws_ecs_service.quest_app.name
}

#
# module.alb
#
output "alb" {
  value = module.alb
}
