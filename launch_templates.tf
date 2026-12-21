data "aws_ssm_parameter" "al2023_ami" {
  name = "/aws/service/ami-amazon-linux-latest/al2023-ami-kernel-default-x86_64"
}

# ==========================================
# Web Tier Launch Template
# ==========================================

resource "aws_launch_template" "web" {
  name_prefix   = "cloudshop-tf-web-"
  image_id      = "ami-08068e827c0359f65"
  instance_type = "t3.micro"
  user_data     = base64encode(file("${path.module}/bootstrap/web-user-data.sh"))

  iam_instance_profile {
    name = aws_iam_instance_profile.web.name
  }

  vpc_security_group_ids = [
    aws_security_group.web.id
  ]

  monitoring {
    enabled = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_protocol_ipv6          = "disabled"
    instance_metadata_tags      = "disabled"
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "cloudshop-terraform-web"
      Tier = "Web"
    }
  }

  tags = {
    Name = "cloudshop-terraform-web-template"
  }
}

# ==========================================
# Application Tier Launch Template
# ==========================================

resource "aws_launch_template" "app" {
  name_prefix   = "cloudshop-tf-app-"
  image_id      = "ami-0b2ebc460c8aa1252"
  instance_type = "t3.micro"

  user_data = base64encode(templatefile(
    "${path.module}/bootstrap/app-user-data.sh",
    {
      db_host       = aws_rds_cluster.cloudshop_aurora.endpoint
      db_name       = aws_rds_cluster.cloudshop_aurora.database_name
      db_secret_arn = aws_secretsmanager_secret.app_database.arn
    }
  ))

  iam_instance_profile {
    name = aws_iam_instance_profile.app.name
  }

  vpc_security_group_ids = [
    aws_security_group.app.id
  ]

  monitoring {
    enabled = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
    http_protocol_ipv6          = "disabled"
    instance_metadata_tags      = "disabled"
  }

  tag_specifications {
    resource_type = "instance"

    tags = {
      Name = "cloudshop-terraform-app"
      Tier = "Application"
    }
  }

  tags = {
    Name = "cloudshop-terraform-app-template"
  }
}