
# ==========================================
# CloudShop - Existing IAM Permissions
# ==========================================

# App role - CloudWatch Agent
resource "aws_iam_role_policy_attachment" "app_cloudwatch" {
  role       = aws_iam_role.cloudshop_app_managed.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# App role - Systems Manager
resource "aws_iam_role_policy_attachment" "app_ssm" {
  role       = aws_iam_role.cloudshop_app_managed.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Web role - CloudWatch Agent
resource "aws_iam_role_policy_attachment" "web_cloudwatch" {
  role       = aws_iam_role.cloudshop_web_managed.name
  policy_arn = "arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

# Web role - Systems Manager
resource "aws_iam_role_policy_attachment" "web_ssm" {
  role       = aws_iam_role.cloudshop_web_managed.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# App role - Database secret access
data "aws_iam_policy_document" "cloudshop_database_secret" {
  statement {
    effect = "Allow"

    actions = [
      "secretsmanager:GetSecretValue"
    ]

    resources = [
      "arn:aws:secretsmanager:eu-west-2:899535647482:secret:cloudshop/database/credentials-dGHZUy"
    ]
  }
}

resource "aws_iam_role_policy" "app_database_secret" {
  name = "CloudShopReadDatabaseSecret"
  role = aws_iam_role.cloudshop_app_managed.name

  policy = data.aws_iam_policy_document.cloudshop_database_secret.json
}

# ==========================================
# CloudShop - IAM Policy Imports
# ==========================================

import {
  to = aws_iam_role_policy_attachment.app_cloudwatch
  id = "cloudshop-app-ec2-role/arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

import {
  to = aws_iam_role_policy_attachment.app_ssm
  id = "cloudshop-app-ec2-role/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

import {
  to = aws_iam_role_policy_attachment.web_cloudwatch
  id = "cloudshop-ec2-ssm-role/arn:aws:iam::aws:policy/CloudWatchAgentServerPolicy"
}

import {
  to = aws_iam_role_policy_attachment.web_ssm
  id = "cloudshop-ec2-ssm-role/arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

import {
  to = aws_iam_role_policy.app_database_secret
  id = "cloudshop-app-ec2-role:CloudShopReadDatabaseSecret"
}
