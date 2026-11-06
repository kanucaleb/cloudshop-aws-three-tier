
# ==========================================
# CloudShop - Existing Internal API DNS Record
# ==========================================

resource "aws_route53_record" "cloudshop_internal_api_managed" {
  zone_id = aws_route53_zone.cloudshop_internal_managed.zone_id

  name = "api.cloudshop.internal"

  type = "A"

  alias {
    name = "dualstack.internal-cloudshop-internal-alb-1560707262.eu-west-2.elb.amazonaws.com."

    zone_id = "ZHURV8PSTC4K8"

    evaluate_target_health = true
  }

  lifecycle {
    prevent_destroy = true
  }
}
