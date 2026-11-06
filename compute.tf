# Existing CloudShop Auto Scaling Groups
data "aws_autoscaling_group" "web" {
  name = "cloudshop-web-asg"
}

data "aws_autoscaling_group" "app" {
  name = "cloudshop-app-asg"
}

# Display existing Auto Scaling Group details
output "cloudshop_asg_details" {
  value = {
    web = {
      name    = data.aws_autoscaling_group.web.name
      min     = data.aws_autoscaling_group.web.min_size
      desired = data.aws_autoscaling_group.web.desired_capacity
      max     = data.aws_autoscaling_group.web.max_size
    }

    app = {
      name    = data.aws_autoscaling_group.app.name
      min     = data.aws_autoscaling_group.app.min_size
      desired = data.aws_autoscaling_group.app.desired_capacity
      max     = data.aws_autoscaling_group.app.max_size
    }
  }
}

# Existing CloudShop EC2 Launch Templates

data "aws_launch_template" "web" {
  name = "cloudshop-web-lt"
}

data "aws_launch_template" "app" {
  name = "cloudshop-app-lt"
}

# Display Launch Template details
output "cloudshop_launch_templates" {
  value = {
    web = {
      id              = data.aws_launch_template.web.id
      default_version = data.aws_launch_template.web.default_version
      latest_version  = data.aws_launch_template.web.latest_version
      image_id        = data.aws_launch_template.web.image_id
      instance_type   = data.aws_launch_template.web.instance_type
    }

    app = {
      id              = data.aws_launch_template.app.id
      default_version = data.aws_launch_template.app.default_version
      latest_version  = data.aws_launch_template.app.latest_version
      image_id        = data.aws_launch_template.app.image_id
      instance_type   = data.aws_launch_template.app.instance_type
    }
  }
}
