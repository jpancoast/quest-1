
#
#   I need to create 2 security groups in here:
#   1. ALB that listens to 80 & 443 and only egresses to the VPC CIDR
#   2. Service SG that only accepts from the ALB SG
#

#  "cidr_block" = "10.0.0.0/16"

resource "aws_security_group" "quest_alb" {
  name        = "quest-alb"
  description = "Allow incoming from 0.0.0.0/0 to 80 & 443.  Allow egress only to the VPC CIDR"
  vpc_id      = data.aws_vpc.quest.id

  tags = {
    Name : "quest-alb"
  }
}

resource "aws_security_group_rule" "quest_alb_ingress_http" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  cidr_blocks       = ["0.0.0.0/0"]
  protocol          = "tcp"
  security_group_id = aws_security_group.quest_alb.id
}

resource "aws_security_group_rule" "quest_alb_ingress_https" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  cidr_blocks       = ["0.0.0.0/0"]
  protocol          = "tcp"
  security_group_id = aws_security_group.quest_alb.id
}

resource "aws_security_group_rule" "quest_alb_egress" {
  type              = "egress"
  from_port         = 3000
  to_port           = 3000
  cidr_blocks       = [data.aws_vpc.quest.cidr_block]
  protocol          = "tcp"
  security_group_id = aws_security_group.quest_alb.id
}

resource "aws_security_group" "quest_service" {
  name        = "quest-service"
  description = "Allow incoming from ALB, egress to 0.0.0.0/0"
  vpc_id      = data.aws_vpc.quest.id

  tags = {
    Name : "quest-service"
  }
}

resource "aws_security_group_rule" "quest_service_ingress" {
  type                     = "ingress"
  from_port                = 3000
  to_port                  = 3000
  source_security_group_id = aws_security_group.quest_alb.id
  protocol                 = "tcp"
  security_group_id        = aws_security_group.quest_service.id
}

resource "aws_security_group_rule" "quest_service_egress" {
  type              = "egress"
  from_port         = 0
  to_port           = 65535
  cidr_blocks       = ["0.0.0.0/0"]
  protocol          = "-1"
  security_group_id = aws_security_group.quest_service.id
}


