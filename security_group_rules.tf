
# ==========================================
# CloudShop - Inbound Security Group Rules
# ==========================================

resource "aws_vpc_security_group_ingress_rule" "public_http" {
  security_group_id = aws_security_group.cloudshop_managed["public_alb"].id
  ip_protocol       = "tcp"
  from_port         = 80
  to_port           = 80
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "public_https" {
  security_group_id = aws_security_group.cloudshop_managed["public_alb"].id
  ip_protocol       = "tcp"
  from_port         = 443
  to_port           = 443
  cidr_ipv4         = "0.0.0.0/0"
}

resource "aws_vpc_security_group_ingress_rule" "web_http" {
  security_group_id            = aws_security_group.cloudshop_managed["web"].id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.cloudshop_managed["public_alb"].id
}

resource "aws_vpc_security_group_ingress_rule" "internal_alb_http" {
  security_group_id            = aws_security_group.cloudshop_managed["internal_alb"].id
  ip_protocol                  = "tcp"
  from_port                    = 80
  to_port                      = 80
  referenced_security_group_id = aws_security_group.cloudshop_managed["web"].id
}

resource "aws_vpc_security_group_ingress_rule" "app_tcp" {
  security_group_id            = aws_security_group.cloudshop_managed["app"].id
  ip_protocol                  = "tcp"
  from_port                    = 4000
  to_port                      = 4000
  referenced_security_group_id = aws_security_group.cloudshop_managed["internal_alb"].id
}

resource "aws_vpc_security_group_ingress_rule" "db_mysql" {
  security_group_id            = aws_security_group.cloudshop_managed["db"].id
  ip_protocol                  = "tcp"
  from_port                    = 3306
  to_port                      = 3306
  referenced_security_group_id = aws_security_group.cloudshop_managed["app"].id
}

# ==========================================
# CloudShop - Outbound Security Group Rules
# ==========================================

resource "aws_vpc_security_group_egress_rule" "cloudshop" {
  for_each = local.cloudshop_security_groups

  security_group_id = aws_security_group.cloudshop_managed[each.key].id
  ip_protocol       = "-1"
  cidr_ipv4         = "0.0.0.0/0"
}
