resource "aws_secretsmanager_secret" "app_database" {
  name        = "cloudshop-tf-app-database-credentials"
  description = "Restricted database credentials for CloudShop application"

  recovery_window_in_days = 30

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name    = "cloudshop-tf-app-database-credentials"
    Project = "CloudShop"
    Tier    = "Application"
  }
}