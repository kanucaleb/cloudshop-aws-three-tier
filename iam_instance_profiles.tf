
# ==========================================
# CloudShop - Existing IAM Instance Profiles
# ==========================================

# App EC2 instance profile
resource "aws_iam_instance_profile" "cloudshop_app_managed" {
  name = "cloudshop-app-ec2-role"
  path = "/"

  role = aws_iam_role.cloudshop_app_managed.name

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}

# Web EC2 instance profile
resource "aws_iam_instance_profile" "cloudshop_web_managed" {
  name = "cloudshop-ec2-ssm-role"
  path = "/"

  role = aws_iam_role.cloudshop_web_managed.name

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}
