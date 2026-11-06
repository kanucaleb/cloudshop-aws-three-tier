
# ============================================================
# CLOUDSHOP - EXISTING APPLICATION LOAD BALANCER TARGET GROUPS
# Region: eu-west-2
# ============================================================

# ------------------------------------------------------------
# 1. WEB TARGET GROUP
# ------------------------------------------------------------

resource "aws_lb_target_group" "cloudshop_web_managed" {

  name = "cloudshop-web-tg"

  port        = 80
  protocol    = "HTTP"
  target_type = "instance"

  vpc_id = aws_vpc.cloudshop_managed.id

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = "/"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2

    matcher = "200"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# ------------------------------------------------------------
# 2. APPLICATION TARGET GROUP
# ------------------------------------------------------------

resource "aws_lb_target_group" "cloudshop_app_managed" {

  name = "cloudshop-app-tg"

  port        = 4000
  protocol    = "HTTP"
  target_type = "instance"

  vpc_id = aws_vpc.cloudshop_managed.id

  health_check {
    enabled             = true
    protocol            = "HTTP"
    path                = "/health"
    port                = "traffic-port"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 5
    unhealthy_threshold = 2

    matcher = "200"
  }

  lifecycle {
    prevent_destroy = true
  }
}
