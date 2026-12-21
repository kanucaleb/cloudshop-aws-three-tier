# Security group for private AWS service endpoints
resource "aws_security_group" "vpc_endpoints" {
  name        = "cloudshop-tf-vpc-endpoints-sg"
  description = "Allow application EC2 instances to reach AWS VPC endpoints"
  vpc_id      = aws_vpc.cloudshop_vpc.id

  ingress {
    description     = "HTTPS from application instances"
    from_port       = 443
    to_port         = 443
    protocol        = "tcp"
    security_groups = [aws_security_group.app.id]
  }

  # Security groups are stateful.
  # Response traffic does not require an outbound rule.
  egress = []

  tags = {
    Name = "cloudshop-tf-vpc-endpoints-sg"
  }
}

# Restrictive Secrets Manager endpoint policy
data "aws_iam_policy_document" "secrets_manager_endpoint" {
  statement {
    sid    = "AllowCloudShopApplicationSecretAccess"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["*"]
    }

    actions = [
      "secretsmanager:GetSecretValue"
    ]

    resources = [
      aws_secretsmanager_secret.app_database.arn
    ]

    condition {
      test     = "ArnEquals"
      variable = "aws:PrincipalArn"
      values   = [aws_iam_role.app.arn]
    }
  }
}

# Secrets Manager Interface VPC Endpoint
resource "aws_vpc_endpoint" "secrets_manager" {
  vpc_id = aws_vpc.cloudshop_vpc.id

  service_name      = "com.amazonaws.eu-west-2.secretsmanager"
  vpc_endpoint_type = "Interface"

  subnet_ids = [
    aws_subnet.cloudshop_subnets["app_1"].id,
    aws_subnet.cloudshop_subnets["app_2"].id
  ]

  security_group_ids = [
    aws_security_group.vpc_endpoints.id
  ]

  private_dns_enabled = true

  policy = data.aws_iam_policy_document.secrets_manager_endpoint.json

  tags = {
    Name = "cloudshop-tf-secretsmanager-endpoint"
  }
}

# Allow application instances to reach Secrets Manager
resource "aws_vpc_security_group_egress_rule" "app_to_secrets_manager" {
  security_group_id = aws_security_group.app.id

  description = "Allow HTTPS to Secrets Manager VPC endpoint"

  referenced_security_group_id = aws_security_group.vpc_endpoints.id

  from_port   = 443
  to_port     = 443
  ip_protocol = "tcp"
}