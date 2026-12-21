resource "aws_security_group" "public_alb" {
  name        = "cloudshop-terraform-public-alb-sg"
  description = "Security group for the public Application Load Balancer"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-public-alb-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "public_alb_https" {
  security_group_id = aws_security_group.public_alb.id

  description = "Allow HTTPS traffic from approved IPv4 CIDR"

  cidr_ipv4   = var.public_access_cidr
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}

resource "aws_security_group" "web" {
  name        = "cloudshop-terraform-web-sg"
  description = "Security group for private web tier EC2 instances"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-web-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "web_from_public_alb" {
  security_group_id = aws_security_group.web.id

  description = "Allow HTTP traffic from the public ALB"

  referenced_security_group_id = aws_security_group.public_alb.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "public_alb_to_web" {
  security_group_id = aws_security_group.public_alb.id

  description = "Allow HTTP traffic to private web servers"

  referenced_security_group_id = aws_security_group.web.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_security_group" "internal_alb" {
  name        = "cloudshop-terraform-internal-alb-sg"
  description = "Security group for the internal Application Load Balancer"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-internal-alb-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "internal_alb_from_web" {
  security_group_id = aws_security_group.internal_alb.id

  description = "Allow HTTP requests from web tier"

  referenced_security_group_id = aws_security_group.web.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "web_to_internal_alb" {
  security_group_id = aws_security_group.web.id

  description = "Allow web tier to access internal ALB"

  referenced_security_group_id = aws_security_group.internal_alb.id

  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}

resource "aws_security_group" "app" {
  name        = "cloudshop-terraform-app-sg"
  description = "Security group for private application servers"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-app-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "app_from_internal_alb" {
  security_group_id = aws_security_group.app.id

  description = "Allow Node.js traffic from internal ALB"

  referenced_security_group_id = aws_security_group.internal_alb.id

  from_port   = 3000
  to_port     = 3000
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "internal_alb_to_app" {
  security_group_id = aws_security_group.internal_alb.id

  description = "Allow internal ALB to reach application servers"

  referenced_security_group_id = aws_security_group.app.id

  from_port   = 3000
  to_port     = 3000
  ip_protocol = "tcp"
}

resource "aws_security_group" "database" {
  name        = "cloudshop-terraform-database-sg"
  description = "Security group for Aurora MySQL database"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  tags = {
    Name = "cloudshop-terraform-database-sg"
  }
}

resource "aws_vpc_security_group_ingress_rule" "database_from_app" {
  security_group_id = aws_security_group.database.id

  description = "Allow MySQL connections from application servers"

  referenced_security_group_id = aws_security_group.app.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "app_to_database" {
  security_group_id = aws_security_group.app.id

  description = "Allow application servers to connect to Aurora MySQL"

  referenced_security_group_id = aws_security_group.database.id

  from_port   = 3306
  to_port     = 3306
  ip_protocol = "tcp"
}
# Allow the public ALB to communicate with
# Cognito authentication endpoints over HTTPS.

resource "aws_vpc_security_group_egress_rule" "public_alb_to_cognito" {
  security_group_id = aws_security_group.public_alb.id

  description = "Allow outbound HTTPS for Cognito authentication"

  cidr_ipv4   = "0.0.0.0/0"
  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
} # Allow HTTP traffic for HTTPS redirection
resource "aws_vpc_security_group_ingress_rule" "public_alb_http" {
  security_group_id = aws_security_group.public_alb.id

  description = "Allow HTTP traffic from approved IPv4 CIDR"

  cidr_ipv4   = var.public_access_cidr
  from_port   = 80
  to_port     = 80
  ip_protocol = "tcp"
}