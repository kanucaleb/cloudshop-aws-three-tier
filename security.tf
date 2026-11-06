# Reference existing CloudShop database secret
data "aws_secretsmanager_secret" "database" {
  name = "cloudshop/database/credentials"
}

# Output secret metadata only
output "cloudshop_database_secret" {
  value = {
    name = data.aws_secretsmanager_secret.database.name
    arn  = data.aws_secretsmanager_secret.database.arn
  }
}

# Reference existing CloudShop App Tier IAM role
data "aws_iam_role" "cloudshop_app" {
  name = "cloudshop-app-ec2-role"
}

# Display IAM role metadata
output "cloudshop_app_iam_role" {
  value = {
    name = data.aws_iam_role.cloudshop_app.name
    arn  = data.aws_iam_role.cloudshop_app.arn
    id   = data.aws_iam_role.cloudshop_app.id
  }
}

# Reference existing CloudShop EC2 instance profile
data "aws_iam_instance_profile" "cloudshop_app" {
  name = "cloudshop-app-ec2-role"
}

# Display instance profile metadata
output "cloudshop_app_instance_profile" {
  value = {
    name = data.aws_iam_instance_profile.cloudshop_app.name
    arn  = data.aws_iam_instance_profile.cloudshop_app.arn
    role = data.aws_iam_instance_profile.cloudshop_app.role_name
  }
}
