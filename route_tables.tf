
# ==========================================
# CloudShop - Managed Route Tables
# ==========================================

locals {
  cloudshop_managed_route_tables = {
    public = {
      id   = "rtb-03666171c0f743667"
      name = "cloudshop-public-rt"
    }

    web = {
      id   = "rtb-017b5d99e40f5da57"
      name = "cloudshop-web-rt"
    }

    app = {
      id   = "rtb-0f47eb255381c8b1c"
      name = "cloudshop-app-rt"
    }

    db = {
      id   = "rtb-080aec3690e91e203"
      name = "cloudshop-db-rt"
    }
  }
}

resource "aws_route_table" "cloudshop_managed" {
  for_each = local.cloudshop_managed_route_tables

  vpc_id = aws_vpc.cloudshop_managed.id

  tags = {
    Name = each.value.name
  }

  lifecycle {
    prevent_destroy = true

    # Temporarily preserve existing routes
    ignore_changes = [route]
  }
}
