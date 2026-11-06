
# ==========================================
# CloudShop - Existing RDS DB Subnet Group
# ==========================================

resource "aws_db_subnet_group" "cloudshop_managed" {
  name = "cloudshop-db-subnet-group"

  description = "Database subnet group for CloudShop Aurora"

  subnet_ids = [
    aws_subnet.cloudshop_managed["db_1"].id,
    aws_subnet.cloudshop_managed["db_2"].id
  ]

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}
