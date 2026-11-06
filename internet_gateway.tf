
# Manage the existing CloudShop Internet Gateway
resource "aws_internet_gateway" "cloudshop_managed" {
  vpc_id = aws_vpc.cloudshop_managed.id

  tags = {
    Name = "cloudshop-igw"
  }

  lifecycle {
    prevent_destroy = true
  }
}
