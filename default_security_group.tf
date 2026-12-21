# Restrict the VPC default security group.
# Application resources must use dedicated security groups.

resource "aws_default_security_group" "cloudshop" {
  vpc_id = aws_vpc.cloudshop_vpc.id

  ingress = []
  egress  = []

  tags = {
    Name = "cloudshop-restricted-default-sg"
  }
}