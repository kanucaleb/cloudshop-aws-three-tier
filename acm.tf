# ==========================================
# Persistent Infrastructure References
# ==========================================

data "terraform_remote_state" "persistent" {
  backend = "local"

  config = {
    path = "${path.module}/persistent/terraform.tfstate"
  }
}

# ==========================================
# Public HTTPS Listener
# ==========================================

resource "aws_lb_listener" "public_https" {
  load_balancer_arn = aws_lb.public.arn
  port              = 443
  protocol          = "HTTPS"

  ssl_policy                                                   = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  routing_http_response_strict_transport_security_header_value = "max-age=300"
  certificate_arn                                              = data.terraform_remote_state.persistent.outputs.acm_certificate_arn

  # Action 1: Authenticate the user

  default_action {
    type  = "authenticate-cognito"
    order = 1

    authenticate_cognito {
      user_pool_arn = data.terraform_remote_state.persistent.outputs.cognito_user_pool_arn

      user_pool_client_id = data.terraform_remote_state.persistent.outputs.cognito_client_id

      user_pool_domain = data.terraform_remote_state.persistent.outputs.cognito_domain

      on_unauthenticated_request = "authenticate"

      scope = "openid email profile"

      session_cookie_name = "CloudShopAuthSession"

      session_timeout = 3600
    }
  }

  # Action 2: Forward authenticated requests

  default_action {
    type             = "forward"
    order            = 2
    target_group_arn = aws_lb_target_group.web.arn
  }

  depends_on = [
    aws_vpc_security_group_egress_rule.public_alb_to_cognito
  ]
}
