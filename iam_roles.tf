
# ==========================================
# CloudShop - Existing IAM Roles
# ==========================================

# EC2 trust policy shared by both roles
data "aws_iam_policy_document" "cloudshop_ec2_trust" {
  statement {
    effect = "Allow"

    actions = [
      "sts:AssumeRole"
    ]

    principals {
      type = "Service"

      identifiers = [
        "ec2.amazonaws.com"
      ]
    }
  }
}

# ------------------------------------------
# APP EC2 IAM ROLE
# ------------------------------------------

resource "aws_iam_role" "cloudshop_app_managed" {
  name = "cloudshop-app-ec2-role"

  path = "/"

  description = "Allows EC2 instances to call AWS services on your behalf."

  max_session_duration = 3600

  assume_role_policy = data.aws_iam_policy_document.cloudshop_ec2_trust.json

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}

# ------------------------------------------
# WEB EC2 IAM ROLE
# ------------------------------------------

resource "aws_iam_role" "cloudshop_web_managed" {
  name = "cloudshop-ec2-ssm-role"

  path = "/"

  description = ""

  max_session_duration = 3600

  assume_role_policy = data.aws_iam_policy_document.cloudshop_ec2_trust.json

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}
