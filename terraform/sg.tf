############################
# Security group for ALB
############################
resource "aws_security_group" "alb" {
  name        = "${local.article_name}-sg-alb"
  description = "Security group for ALB"
  vpc_id      = var.create_vpc ? module.vpc[0].vpc_id : var.vpc_id

  tags = merge(local.default_tags, {
    Name = "${local.article_name}-sg-alb"
  })
}

resource "aws_vpc_security_group_ingress_rule" "allow_all_http" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTP traffic from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_all_https" {
  security_group_id = aws_security_group.alb.id
  description       = "Allow HTTPS traffic from anywhere"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}

resource "aws_vpc_security_group_egress_rule" "http_to_ec2" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Allow outbound HTTP traffic to EC2 instances"
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}

resource "aws_vpc_security_group_egress_rule" "https_to_ec2" {
  security_group_id            = aws_security_group.alb.id
  description                  = "Allow outbound HTTPS traffic to EC2 instances"
  referenced_security_group_id = aws_security_group.ec2.id
  from_port                    = 443
  ip_protocol                  = "tcp"
  to_port                      = 443
}

############################
# Security group for EC2
############################
resource "aws_security_group" "ec2" {
  name        = "${local.article_name}-sg-ec2"
  description = "Security group for EC2"
  vpc_id      = var.create_vpc ? module.vpc[0].vpc_id : var.vpc_id

  tags = merge(local.default_tags, {
    Name = "${local.article_name}-sg-ec2"
  })
}

resource "aws_vpc_security_group_ingress_rule" "http_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTP traffic from ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 80
  ip_protocol                  = "tcp"
  to_port                      = 80
}

resource "aws_vpc_security_group_ingress_rule" "https_from_alb" {
  security_group_id            = aws_security_group.ec2.id
  description                  = "Allow HTTPS traffic from ALB"
  referenced_security_group_id = aws_security_group.alb.id
  from_port                    = 443
  ip_protocol                  = "tcp"
  to_port                      = 443
}

resource "aws_vpc_security_group_egress_rule" "https_internet" {
  security_group_id = aws_security_group.ec2.id
  description       = "Allow outbound HTTPS traffic to the internet for userdata script"
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 443
  ip_protocol       = "tcp"
  to_port           = 443
}