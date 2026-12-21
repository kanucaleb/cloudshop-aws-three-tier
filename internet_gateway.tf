resource "aws_internet_gateway" "cloudshop_igw" {
  vpc_id = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-igw"
  }
}
