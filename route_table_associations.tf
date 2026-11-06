
# ==========================================
# CloudShop - Route Table Associations
# ==========================================

locals {
  cloudshop_route_table_associations = {
    public_1 = "public"
    public_2 = "public"

    web_1 = "web"
    web_2 = "web"

    app_1 = "app"
    app_2 = "app"

    db_1 = "db"
    db_2 = "db"
  }
}

resource "aws_route_table_association" "cloudshop_managed" {
  for_each = local.cloudshop_route_table_associations

  subnet_id = aws_subnet.cloudshop_managed[each.key].id

  route_table_id = aws_route_table.cloudshop_managed[each.value].id

  lifecycle {
    prevent_destroy = true
  }
}
