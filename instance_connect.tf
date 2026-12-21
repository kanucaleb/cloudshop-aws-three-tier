# Dedicated security group for EC2 Instance Connect
resource "aws_security_group" "instance_connect" {
  name        = "cloudshop-terraform-instance-connect-sg"
  description = "Security group for EC2 Instance Connect Endpoint"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-instance-connect-sg"
  }
}

# Allow the endpoint to initiate SSH to backend instances
resource "aws_vpc_security_group_egress_rule" "instance_connect_to_app" {
  security_group_id            = aws_security_group.instance_connect.id
  referenced_security_group_id = aws_security_group.app.id

  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22

  description = "Allow SSH from endpoint to application instances"
}

# Allow backend instances to receive SSH from the endpoint
resource "aws_vpc_security_group_ingress_rule" "app_from_instance_connect" {
  security_group_id            = aws_security_group.app.id
  referenced_security_group_id = aws_security_group.instance_connect.id

  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22

  description = "Allow SSH from EC2 Instance Connect Endpoint"
}

# Create EC2 Instance Connect Endpoint
resource "aws_ec2_instance_connect_endpoint" "cloudshop" {
  subnet_id          = aws_subnet.cloudshop_subnets["app_1"].id
  security_group_ids = [aws_security_group.instance_connect.id]
  preserve_client_ip = false

  tags = {
    Name = "cloudshop-terraform-instance-connect"
  }
}