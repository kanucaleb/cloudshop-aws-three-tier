
# ==========================================
# CloudShop - Managed Launch Templates
# ==========================================

resource "aws_launch_template" "cloudshop_web_managed" {
  name = "cloudshop-web-lt"

  image_id      = "ami-0ce9307df37a60a62"
  instance_type = "t4g.micro"

  vpc_security_group_ids = [
    aws_security_group.cloudshop_managed["web"].id
  ]

  iam_instance_profile {
    arn = "arn:aws:iam::899535647482:instance-profile/cloudshop-ec2-ssm-role"
  }

  tag_specifications {
    resource_type = "volume"

    tags = {
      Name    = "cloudshop-web-ebs"
      Project = "CloudShop"
    }
  }

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_launch_template" "cloudshop_app_managed" {
  name = "cloudshop-app-lt"

  image_id      = "ami-0104fff6b271d15bf"
  instance_type = "t4g.micro"

  vpc_security_group_ids = [
    aws_security_group.cloudshop_managed["app"].id
  ]

  iam_instance_profile {
    arn = data.aws_iam_instance_profile.cloudshop_app.arn
  }

  lifecycle {
    prevent_destroy = true
  }
}
