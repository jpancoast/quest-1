
#
#   Use the already existing cert for jpancoast.dev
#   Create ECS task
#   Create TG
#   create the ALB & listeners, using the module.  set Target_group_arn in the alb module call
#

resource "aws_lb_target_group" "quest_tg" {
  name        = "quest-tg"
  port        = 3000
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = data.aws_vpc.quest.id

  health_check {
    healthy_threshold   = 2
    interval            = 30
    path                = "/docker"
    port                = 3000
    protocol            = "HTTP"
    unhealthy_threshold = 2
  }

}

resource "aws_ecs_cluster" "quest_cluster" {
  name = "quest-cluster"
}

resource "aws_ecs_task_definition" "quest_app" {
  family                   = "quest-app"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"

  container_definitions = jsonencode(
    [
      {
        name  = "quest-app"
        image = local.container_address

        portMappings = [
          {
            containerPort = 3000
            protocol      = "tcp"
          }
        ]

        #
        #   If Production, I would add logs
        #
      }
    ]
  )
}

resource "aws_ecs_service" "quest_app" {
  name = "quest-app-service"

  task_definition = aws_ecs_task_definition.quest_app.arn
  desired_count   = 1
  launch_type     = "FARGATE"
  cluster         = aws_ecs_cluster.quest_cluster.id

  network_configuration {
    subnets         = local.private_subnet_ids
    security_groups = [data.aws_security_group.quest_service.id]
  }

  load_balancer {
    container_name   = "quest-app"
    container_port   = 3000
    target_group_arn = aws_lb_target_group.quest_tg.arn
  }
}

module "alb" {
  source  = "terraform-aws-modules/alb/aws"
  version = "10.5.1"

  name    = "quest-alb"
  vpc_id  = data.aws_vpc.quest.id
  subnets = local.public_subnet_ids


  #
  # If this was production, I'd probably enable the below logging:
  #
  #  access_logs = {
  #    bucket = <logging_bucket>
  #    prefix = "access-logs"
  #  }
  #
  #  connection_logs = {
  #    bucket  = <logging_bucket>
  #    enabled = true
  #    prefix  = "connection-logs"
  #  }
  #
  #  health_check_logs = {
  #    bucket = <logging_bucket>
  #    prefix = "health-check-logs"
  #  }

  client_keep_alive = 3600

  create_security_group = false
  security_groups       = [data.aws_security_group.quest_alb.id]

  listeners = {
    http-https-redirect = {
      port     = 80
      protocol = "HTTP"

      redirect = {
        port        = "443"
        protocol    = "HTTPS"
        status_code = "HTTP_301"
      }
    }

    https = {
      port            = 443
      protocol        = "HTTPS"
      ssl_policy      = "ELBSecurityPolicy-TLS13-1-2-Res-2021-06"
      certificate_arn = data.aws_acm_certificate.jpancoast_dev.id

      forward = {
        target_group_arn = aws_lb_target_group.quest_tg.arn
      }
    }
  }
}
