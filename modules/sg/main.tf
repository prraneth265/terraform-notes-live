resource "aws_security_group" "alb_sg" {

  name        = "alb-sg-group"
  description = "Allow HTTP/HTTPS inbound traffic to ALB"
  vpc_id      = var.vpc_id

  tags = {
    Name = "alb-sg"
  }
}

resource "aws_vpc_security_group_egress_rule" "alb_egress" {
  description       = "egress rule for alb"
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  description       = "Allow HTTP inbound traffic to ALB"
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.http
  ip_protocol       = "tcp"
  to_port           = var.http
}

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  description       = "Allow HTTPS inbound traffic to ALB"
  security_group_id = aws_security_group.alb_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.https
  ip_protocol       = "tcp"
  to_port           = var.https
}
# ec2 sg 

resource "aws_security_group" "ec2_sg" {
  name        = "ec2-security-group"
  description = "Allow inbound traffic onlt from the Alb"
  vpc_id      = var.vpc_id
  tags = {
    Name = "ec2-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "ec2_from_alb" {
  description                  = "Allow alb to ec2 to 80 "
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id
  from_port                    = var.app_port
  ip_protocol                  = "tcp"
  to_port                      = var.app_port
}

resource "aws_vpc_security_group_egress_rule" "ec2_egress" {
  description       = "Allow outbound all traffic "
  security_group_id = aws_security_group.ec2_sg.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}
