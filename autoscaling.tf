# ==========================================
# Web Tier Auto Scaling Group
# ==========================================

resource "aws_autoscaling_group" "web" {
  name = "cloudshop-tf-web-asg"

  min_size         = 1
  max_size         = 2
  desired_capacity = 1

  default_instance_warmup = 300

  metrics_granularity = "1Minute"

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances"
  ]

  vpc_zone_identifier = [
    aws_subnet.cloudshop_subnets["web_1"].id,
    aws_subnet.cloudshop_subnets["web_2"].id
  ]

  target_group_arns = [
    aws_lb_target_group.web.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  depends_on = [
    aws_route53_record.app
  ]

  lifecycle {
    ignore_changes = [desired_capacity]
  }

  tag {
    key                 = "Name"
    value               = "cloudshop-terraform-web-asg"
    propagate_at_launch = true
  }
}

# ==========================================
# Application Tier Auto Scaling Group
# ==========================================

resource "aws_autoscaling_group" "app" {
  name = "cloudshop-tf-app-asg"

  min_size         = 1
  max_size         = 2
  desired_capacity = 1

  default_instance_warmup = 300

  metrics_granularity = "1Minute"

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupPendingInstances",
    "GroupTerminatingInstances",
    "GroupTotalInstances"
  ]

  vpc_zone_identifier = [
    aws_subnet.cloudshop_subnets["app_1"].id,
    aws_subnet.cloudshop_subnets["app_2"].id
  ]

  target_group_arns = [
    aws_lb_target_group.app.arn
  ]

  health_check_type         = "ELB"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  depends_on = [
    aws_rds_cluster_instance.cloudshop_aurora_writer,
    aws_vpc_endpoint.secrets_manager,
    aws_iam_role_policy.app_database_secret
  ]

  lifecycle {
    ignore_changes = [desired_capacity]
  }

  tag {
    key                 = "Name"
    value               = "cloudshop-terraform-app-asg"
    propagate_at_launch = true
  }
}

# ==========================================
# Web Tier Target Tracking Scaling Policy
# ==========================================

resource "aws_autoscaling_policy" "web_cpu" {
  name                   = "cloudshop-tf-web-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value     = 50
    disable_scale_in = false
  }
}

# ==========================================
# Application Tier Target Tracking Scaling Policy
# ==========================================

resource "aws_autoscaling_policy" "app_cpu" {
  name                   = "cloudshop-tf-app-cpu-scaling"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value     = 50
    disable_scale_in = false
  }
}