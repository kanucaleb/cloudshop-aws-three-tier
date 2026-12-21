resource "aws_lb" "public" {
  name               = "cloudshop-tf-public-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.public_alb.id
  ]

  subnets = [
    aws_subnet.cloudshop_subnets["public_1"].id,
    aws_subnet.cloudshop_subnets["public_2"].id
  ]

  enable_deletion_protection = false
  drop_invalid_header_fields = true
  desync_mitigation_mode     = "defensive"

  tags = {
    Name = "cloudshop-terraform-public-alb"
  }
}

resource "aws_lb" "internal" {
  name               = "cloudshop-tf-internal-alb"
  internal           = true
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.internal_alb.id
  ]

  subnets = [
    aws_subnet.cloudshop_subnets["app_1"].id,
    aws_subnet.cloudshop_subnets["app_2"].id
  ]

  enable_deletion_protection = false
  drop_invalid_header_fields = true
  desync_mitigation_mode     = "defensive"

  tags = {
    Name = "cloudshop-terraform-internal-alb"
  }
}