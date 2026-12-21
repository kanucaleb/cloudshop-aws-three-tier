# ==========================================
# Cognito User Pool
# ==========================================

resource "aws_cognito_user_pool" "cloudshop" {
  name           = "cloudshop-user-pool"
  user_pool_tier = "LITE"

  username_attributes      = ["email"]
  auto_verified_attributes = ["email"]

  deletion_protection = "ACTIVE"

  admin_create_user_config {
    allow_admin_create_user_only = true
  }

  password_policy {
    minimum_length                   = 12
    require_lowercase                = true
    require_uppercase                = true
    require_numbers                  = true
    require_symbols                  = true
    temporary_password_validity_days = 7
  }

  account_recovery_setting {
    recovery_mechanism {
      name     = "verified_email"
      priority = 1
    }
  }

  mfa_configuration = "ON"

  software_token_mfa_configuration {
    enabled = true
  }
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name = "cloudshop-cognito-user-pool"
  }
}

# ==========================================
# Cognito Application Client
# ==========================================

resource "aws_cognito_user_pool_client" "cloudshop" {
  name         = "cloudshop-alb-client"
  user_pool_id = aws_cognito_user_pool.cloudshop.id

  generate_secret = true

  allowed_oauth_flows_user_pool_client = true
  allowed_oauth_flows                  = ["code"]
  allowed_oauth_scopes                 = ["openid", "email", "profile"]

  supported_identity_providers = ["COGNITO"]

  callback_urls = [
    "https://calebcloudshopdemo.co.uk/oauth2/idpresponse"
  ]

  logout_urls = [
    "https://calebcloudshopdemo.co.uk/"
  ]

  prevent_user_existence_errors = "ENABLED"
  enable_token_revocation       = true

  access_token_validity  = 60
  id_token_validity      = 60
  refresh_token_validity = 1

  token_validity_units {
    access_token  = "minutes"
    id_token      = "minutes"
    refresh_token = "days"
  }
}

# ==========================================
# Cognito Authentication Domain
# ==========================================

resource "aws_cognito_user_pool_domain" "cloudshop" {
  domain       = "cloudshop-demo-899535647482"
  user_pool_id = aws_cognito_user_pool.cloudshop.id

  managed_login_version = 1
}