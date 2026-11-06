
# ==========================================
# CloudShop - Managed Security Groups
# ==========================================

resource "aws_security_group" "cloudshop_managed" {
  for_each = local.cloudshop_security_groups

  name        = data.aws_security_group.cloudshop[each.key].name
  description = data.aws_security_group.cloudshop[each.key].description
  vpc_id      = aws_vpc.cloudshop_managed.id

  tags = {}

  lifecycle {
    prevent_destroy = true

    # Temporarily preserve existing firewall rules
    ignore_changes = [
      ingress,
      egress
    ]
  }
}
