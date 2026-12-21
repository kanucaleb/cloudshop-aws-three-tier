resource "aws_route_table" "public" {
  vpc_id = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-public-rt"
  }
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.cloudshop_igw.id
}

resource "aws_route_table_association" "public" {
  for_each = {
    public_1 = aws_subnet.cloudshop_subnets["public_1"].id
    public_2 = aws_subnet.cloudshop_subnets["public_2"].id
  }

  subnet_id      = each.value
  route_table_id = aws_route_table.public.id
}

locals {
  private_route_tables = {
    web = "Web"
    app = "App"
    db  = "Database"
  }

  private_subnet_associations = {
    web_1 = "web"
    web_2 = "web"
    app_1 = "app"
    app_2 = "app"
    db_1  = "db"
    db_2  = "db"
  }
}

resource "aws_route_table" "private" {
  for_each = local.private_route_tables

  vpc_id = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-${each.key}-private-rt"
    Tier = each.value
  }
}

resource "aws_route_table_association" "private" {
  for_each = local.private_subnet_associations

  subnet_id = aws_subnet.cloudshop_subnets[each.key].id

  route_table_id = aws_route_table.private[each.value].id
}
