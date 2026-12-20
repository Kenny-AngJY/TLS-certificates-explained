locals {
  name = "self-signed-cert"

  default_tags = {
    stack       = local.name
    terraform   = true
    description = "Demonstration of self-signed certificate for EC2"
  }
  article_name = "self-signed-cert"
}

module "vpc" {
  count              = var.create_vpc ? 1 : 0
  source             = "./modules/vpc"
  stack_name         = local.name
  vpc_cidr_block     = "10.1.0.0/16"
  create_nat_gateway = true

  list_of_azs                = ["ap-southeast-1a", "ap-southeast-1b", "ap-southeast-1c"]
  list_of_public_cidr_range  = ["10.1.101.0/24", "10.1.102.0/24", "10.1.103.0/24"]
  list_of_private_cidr_range = ["10.1.1.0/24", "10.1.2.0/24", "10.1.3.0/24"]

  default_tags = local.default_tags
}

# ALB
resource "aws_lb" "alb" {
  name               = "${local.article_name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.alb.id]
  subnets            = var.create_vpc ? module.vpc[0].list_of_public_subnet_ids : var.list_of_public_subnet_ids

  enable_deletion_protection = false

  tags = local.default_tags

  depends_on = [module.vpc]
}

# Launch template
resource "aws_launch_template" "ec2" {
  name = "${local.article_name}-launch-template"

  block_device_mappings {
    device_name = "/dev/sdf"

    ebs {
      volume_size = 20
    }
  }

  ebs_optimized = true

  iam_instance_profile {
    name = aws_iam_instance_profile.profile.name
  }

  image_id = var.ami_id

  instance_market_options {
    market_type = "spot"
  }

  instance_type = "t3.micro"

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    instance_metadata_tags      = "enabled"
  }

  monitoring {
    enabled = true
  }

  vpc_security_group_ids = [aws_security_group.ec2.id]

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "${local.article_name}-ec2-instance"
    }
  }

  user_data = filebase64("./scripts/user_data.sh")
}

# EC2
resource "aws_instance" "ec2" {
  subnet_id = var.create_vpc ? module.vpc[0].list_of_private_subnet_ids[0] : var.list_of_private_subnet_ids[0]
  launch_template {
    id      = aws_launch_template.ec2.id
    version = "$Latest"
  }
  depends_on = [module.vpc]

  lifecycle {
    ignore_changes = [
      # Ignore changes to the user_data field, as it is base64 encoded and will change on every apply
      user_data,
      tags,
      tags_all
    ]
  }

}

# Target group
resource "aws_lb_target_group" "ec2_http" {
  name     = "${local.article_name}-tg-http"
  port     = 80
  protocol = "HTTP"
  vpc_id   = var.create_vpc ? module.vpc[0].vpc_id : var.vpc_id
}

resource "aws_lb_target_group_attachment" "ec2_http" {
  target_group_arn = aws_lb_target_group.ec2_http.arn
  target_id        = aws_instance.ec2.id
  port             = 80
}

resource "aws_lb_target_group" "ec2_https" {
  count    = var.enabled_https_traffic_to_EC2 ? 1 : 0
  name     = "${local.article_name}-tg-https"
  port     = 443
  protocol = "HTTPS"
  vpc_id   = var.create_vpc ? module.vpc[0].vpc_id : var.vpc_id
}

resource "aws_lb_target_group_attachment" "ec2_https" {
  count            = var.enabled_https_traffic_to_EC2 ? 1 : 0
  target_group_arn = aws_lb_target_group.ec2_https[0].arn
  target_id        = aws_instance.ec2.id
  port             = 443
}

# Listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.ec2_http.arn
  }
}

resource "aws_lb_listener" "https" {
  count             = var.create_https_listener ? 1 : 0
  load_balancer_arn = aws_lb.alb.arn
  port              = "443"
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-Res-PQ-2025-09"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = var.enabled_https_traffic_to_EC2 ? aws_lb_target_group.ec2_https[0].arn : aws_lb_target_group.ec2_http.arn
  }
}
