# EC2 trust relationship
data "aws_iam_policy_document" "ec2_assume_role" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

# Web tier IAM role
resource "aws_iam_role" "web" {
  name               = "cloudshop-tf-web-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "cloudshop-terraform-web-role"
  }
}

# Application tier IAM role
resource "aws_iam_role" "app" {
  name               = "cloudshop-tf-app-role"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume_role.json

  tags = {
    Name = "cloudshop-terraform-app-role"
  }
}

# Web tier instance profile
resource "aws_iam_instance_profile" "web" {
  name = "cloudshop-tf-web-profile"
  role = aws_iam_role.web.name
}

# Application tier instance profile
resource "aws_iam_instance_profile" "app" {
  name = "cloudshop-tf-app-profile"
  role = aws_iam_role.app.name
}

# Allow application instances to retrieve
# only the authorised database secret.
resource "aws_iam_role_policy" "app_database_secret" {
  name = "cloudshop-tf-app-database-secret"
  role = aws_iam_role.app.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "ReadCloudShopDatabaseSecret"
        Effect = "Allow"

        Action = [
          "secretsmanager:GetSecretValue"
        ]

        Resource = [
          aws_secretsmanager_secret.app_database.arn
        ]
      }
    ]
  })
}