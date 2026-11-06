
# ==========================================
# CloudShop - Existing Auto Scaling Groups
# ==========================================

# ------------------------------------------
# APP TIER AUTO SCALING GROUP
# ------------------------------------------

resource "aws_autoscaling_group" "cloudshop_app_managed" {
  name             = "cloudshop-app-asg"
  min_size         = 0
  max_size         = 2
  desired_capacity = 0

  vpc_zone_identifier = [
    aws_subnet.cloudshop_managed["app_1"].id,
    aws_subnet.cloudshop_managed["app_2"].id
  ]

  launch_template {
    id      = aws_launch_template.cloudshop_app_managed.id
    version = "$Latest"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300

  target_group_arns = [
    "arn:aws:elasticloadbalancing:eu-west-2:899535647482:targetgroup/cloudshop-app-tg/a1f14ce8ec8a09a6"
  ]

  instance_maintenance_policy {
    min_healthy_percentage = 100
    max_healthy_percentage = 200
  }

  tag {
    key                 = "Name"
    value               = "cloudshop-app-asg-ec2"
    propagate_at_launch = true
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      force_delete,
      force_delete_warm_pool,
      ignore_failed_scaling_activities,
      wait_for_capacity_timeout
    ]
  }
}

# ------------------------------------------
# WEB TIER AUTO SCALING GROUP
# ------------------------------------------

resource "aws_autoscaling_group" "cloudshop_web_managed" {
  name             = "cloudshop-web-asg"
  min_size         = 0
  max_size         = 2
  desired_capacity = 0

  vpc_zone_identifier = [
    aws_subnet.cloudshop_managed["web_1"].id,
    aws_subnet.cloudshop_managed["web_2"].id
  ]

  launch_template {
    id      = aws_launch_template.cloudshop_web_managed.id
    version = "$Default"
  }

  health_check_type         = "ELB"
  health_check_grace_period = 300

  target_group_arns = [
    "arn:aws:elasticloadbalancing:eu-west-2:899535647482:targetgroup/cloudshop-web-tg/cc63fbd2c50f1e5c"
  ]

  instance_maintenance_policy {
    min_healthy_percentage = 100
    max_healthy_percentage = 200
  }

  tag {
    key                 = "Name"
    value               = "cloudshop-web-asg-ec2"
    propagate_at_launch = true
  }

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      force_delete,
      force_delete_warm_pool,
      ignore_failed_scaling_activities,
      wait_for_capacity_timeout
    ]
  }
}
