
# Manage the eight existing CloudShop subnets
resource "aws_subnet" "cloudshop_managed" {
  for_each = local.cloudshop_subnets

  vpc_id            = aws_vpc.cloudshop_managed.id
  cidr_block        = data.aws_subnet.cloudshop[each.key].cidr_block
  availability_zone = data.aws_subnet.cloudshop[each.key].availability_zone

  tags = data.aws_subnet.cloudshop[each.key].tags

  lifecycle {
    prevent_destroy = true
  }
}
