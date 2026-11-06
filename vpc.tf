
# Manage the existing CloudShop VPC
resource "aws_vpc" "cloudshop_managed" {
  cidr_block = "10.0.0.0/16"

  enable_dns_support   = true
  enable_dns_hostnames = true

  tags = {
    Name = "cloudshop-vpc"
  }

  lifecycle {
    prevent_destroy = true
  }
}
