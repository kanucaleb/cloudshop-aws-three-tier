
# ==========================================
# CloudShop - Route 53 DNS Configuration
# ==========================================

# Reference existing CloudShop private hosted zone
data "aws_route53_zone" "cloudshop_internal" {
  name         = "cloudshop.internal."
  private_zone = true
}

# Display existing private hosted zone details
output "cloudshop_private_hosted_zone" {
  value = {
    id   = data.aws_route53_zone.cloudshop_internal.zone_id
    name = data.aws_route53_zone.cloudshop_internal.name
  }
}

# ==========================================
# Internal API DNS Record
# ==========================================

# Document the existing internal API DNS record
locals {
  cloudshop_api_dns = {
    name    = "api.cloudshop.internal."
    type    = "A"
    zone_id = data.aws_route53_zone.cloudshop_internal.zone_id
  }
}

# Display internal API DNS information
output "cloudshop_internal_api_dns" {
  value = local.cloudshop_api_dns
}
