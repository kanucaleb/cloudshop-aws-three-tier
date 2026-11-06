
# ==========================================
# CloudShop - Existing Route 53 Private Zone
# ==========================================

resource "aws_route53_zone" "cloudshop_internal_managed" {
  name = "cloudshop.internal"

  comment = "Private DNS for CloudShop"

  vpc {
    vpc_id     = aws_vpc.cloudshop_managed.id
    vpc_region = "eu-west-2"
  }

  force_destroy = false

  tags = {
    Environment = "Development"
    ManagedBy   = "Manual"
    Project     = "CloudShop"
    name        = "cloudshop-private-hosted-zone"
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      force_destroy
    ]
  }
}
