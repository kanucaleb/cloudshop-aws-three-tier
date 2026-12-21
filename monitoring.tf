# ==========================================
# SNS Monitoring Topic
# ==========================================

resource "aws_sns_topic" "monitoring_alerts" {
  name = "cloudshop-tf-monitoring-alerts"

  tags = {
    Name    = "cloudshop-tf-monitoring-alerts"
    Project = "CloudShop"
    Purpose = "Infrastructure Monitoring"
  }
}

# ==========================================
# SNS Email Subscription
# ==========================================

resource "aws_sns_topic_subscription" "monitoring_email" {
  topic_arn = aws_sns_topic.monitoring_alerts.arn
  protocol  = "email"
  endpoint  = var.monitoring_email
}

# ==========================================
# Application Tier High CPU Alarm
# ==========================================

resource "aws_cloudwatch_metric_alarm" "app_high_cpu" {
  alarm_name          = "cloudshop-tf-app-high-cpu"
  alarm_description   = "Application tier average CPU utilisation is too high"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.app.name
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  tags = {
    Name    = "cloudshop-tf-app-high-cpu"
    Project = "CloudShop"
    Tier    = "Application"
  }
}

# ==========================================
# Web Tier High CPU Alarm
# ==========================================

resource "aws_cloudwatch_metric_alarm" "web_high_cpu" {
  alarm_name          = "cloudshop-tf-web-high-cpu"
  alarm_description   = "Web tier average CPU utilisation is too high"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    AutoScalingGroupName = aws_autoscaling_group.web.name
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  tags = {
    Name    = "cloudshop-tf-web-high-cpu"
    Project = "CloudShop"
    Tier    = "Web"
  }
}

# ==========================================
# Application ASG Capacity Alarm
# ==========================================

resource "aws_cloudwatch_metric_alarm" "app_capacity_deficit" {
  alarm_name          = "cloudshop-tf-app-capacity-deficit"
  alarm_description   = "Application ASG has fewer in-service instances than desired"
  comparison_operator = "GreaterThanThreshold"

  threshold           = 0
  evaluation_periods  = 5
  datapoints_to_alarm = 5

  metric_query {
    id          = "desired"
    return_data = false

    metric {
      namespace   = "AWS/AutoScaling"
      metric_name = "GroupDesiredCapacity"
      period      = 60
      stat        = "Average"

      dimensions = {
        AutoScalingGroupName = aws_autoscaling_group.app.name
      }
    }
  }

  metric_query {
    id          = "inservice"
    return_data = false

    metric {
      namespace   = "AWS/AutoScaling"
      metric_name = "GroupInServiceInstances"
      period      = 60
      stat        = "Average"

      dimensions = {
        AutoScalingGroupName = aws_autoscaling_group.app.name
      }
    }
  }

  metric_query {
    id          = "deficit"
    expression  = "desired - inservice"
    label       = "Application ASG Capacity Deficit"
    return_data = true
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  ok_actions = [
    aws_sns_topic.monitoring_alerts.arn
  ]

  tags = {
    Name    = "cloudshop-tf-app-capacity-deficit"
    Project = "CloudShop"
    Tier    = "Application"
  }
}
resource "aws_cloudwatch_metric_alarm" "web_capacity_deficit" {
  alarm_name          = "cloudshop-tf-web-capacity-deficit"
  alarm_description   = "Web ASG has fewer in-service instances than desired"
  comparison_operator = "GreaterThanThreshold"
  threshold           = 0
  evaluation_periods  = 5
  datapoints_to_alarm = 5

  metric_query {
    id          = "desired"
    return_data = false

    metric {
      namespace   = "AWS/AutoScaling"
      metric_name = "GroupDesiredCapacity"
      period      = 60
      stat        = "Average"

      dimensions = {
        AutoScalingGroupName = aws_autoscaling_group.web.name
      }
    }
  }

  metric_query {
    id          = "inservice"
    return_data = false

    metric {
      namespace   = "AWS/AutoScaling"
      metric_name = "GroupInServiceInstances"
      period      = 60
      stat        = "Average"

      dimensions = {
        AutoScalingGroupName = aws_autoscaling_group.web.name
      }
    }
  }

  metric_query {
    id          = "deficit"
    expression  = "desired - inservice"
    label       = "Web ASG Capacity Deficit"
    return_data = true
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-web-capacity-deficit"
    Project = "CloudShop"
    Tier    = "Web"
  }
}
resource "aws_cloudwatch_metric_alarm" "web_unhealthy_targets" {
  alarm_name          = "cloudshop-tf-web-unhealthy-targets"
  alarm_description   = "Public ALB has unhealthy web targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  statistic   = "Maximum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 1

  dimensions = {
    LoadBalancer = aws_lb.public.arn_suffix
    TargetGroup  = aws_lb_target_group.web.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-web-unhealthy-targets"
    Project = "CloudShop"
    Tier    = "Web"
  }
}
resource "aws_cloudwatch_metric_alarm" "app_unhealthy_targets" {
  alarm_name          = "cloudshop-tf-app-unhealthy-targets"
  alarm_description   = "Internal ALB has unhealthy application targets"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "UnHealthyHostCount"
  statistic   = "Maximum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 1

  dimensions = {
    LoadBalancer = aws_lb.internal.arn_suffix
    TargetGroup  = aws_lb_target_group.app.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-app-unhealthy-targets"
    Project = "CloudShop"
    Tier    = "Application"
  }
}
resource "aws_cloudwatch_metric_alarm" "web_no_healthy_targets" {
  alarm_name          = "cloudshop-tf-web-no-healthy-targets"
  alarm_description   = "Public ALB has no healthy web targets"
  comparison_operator = "LessThanThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HealthyHostCount"
  statistic   = "Minimum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 1

  dimensions = {
    LoadBalancer = aws_lb.public.arn_suffix
    TargetGroup  = aws_lb_target_group.web.arn_suffix
  }

  treat_missing_data = "breaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-web-no-healthy-targets"
    Project = "CloudShop"
    Tier    = "Web"
  }
}
resource "aws_cloudwatch_metric_alarm" "app_no_healthy_targets" {
  alarm_name          = "cloudshop-tf-app-no-healthy-targets"
  alarm_description   = "Internal ALB has no healthy application targets"
  comparison_operator = "LessThanThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HealthyHostCount"
  statistic   = "Minimum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 1

  dimensions = {
    LoadBalancer = aws_lb.internal.arn_suffix
    TargetGroup  = aws_lb_target_group.app.arn_suffix
  }

  treat_missing_data = "breaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-app-no-healthy-targets"
    Project = "CloudShop"
    Tier    = "Application"
  }
}
resource "aws_cloudwatch_metric_alarm" "public_alb_5xx" {
  alarm_name          = "cloudshop-tf-public-alb-5xx"
  alarm_description   = "Public ALB is generating HTTP 5XX errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_ELB_5XX_Count"
  statistic   = "Sum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 2
  threshold           = 5

  dimensions = {
    LoadBalancer = aws_lb.public.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-public-alb-5xx"
    Project = "CloudShop"
    Tier    = "Web"
  }
}
resource "aws_cloudwatch_metric_alarm" "internal_alb_5xx" {
  alarm_name          = "cloudshop-tf-internal-alb-5xx"
  alarm_description   = "Internal ALB is generating HTTP 5XX errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_ELB_5XX_Count"
  statistic   = "Sum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 2
  threshold           = 5

  dimensions = {
    LoadBalancer = aws_lb.internal.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-internal-alb-5xx"
    Project = "CloudShop"
    Tier    = "Application"
  }
}
resource "aws_cloudwatch_metric_alarm" "public_target_5xx" {
  alarm_name          = "cloudshop-tf-public-target-5xx"
  alarm_description   = "Web targets are returning HTTP 5XX errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_Target_5XX_Count"
  statistic   = "Sum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 2
  threshold           = 5

  dimensions = {
    LoadBalancer = aws_lb.public.arn_suffix
    TargetGroup  = aws_lb_target_group.web.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-public-target-5xx"
    Project = "CloudShop"
    Tier    = "Web"
  }
}
resource "aws_cloudwatch_metric_alarm" "internal_target_5xx" {
  alarm_name          = "cloudshop-tf-internal-target-5xx"
  alarm_description   = "Application targets are returning HTTP 5XX errors"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/ApplicationELB"
  metric_name = "HTTPCode_Target_5XX_Count"
  statistic   = "Sum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 2
  threshold           = 5

  dimensions = {
    LoadBalancer = aws_lb.internal.arn_suffix
    TargetGroup  = aws_lb_target_group.app.arn_suffix
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-internal-target-5xx"
    Project = "CloudShop"
    Tier    = "Application"
  }
}
resource "aws_cloudwatch_metric_alarm" "aurora_high_cpu" {
  alarm_name          = "cloudshop-tf-aurora-high-cpu"
  alarm_description   = "Aurora writer CPU utilisation is too high"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/RDS"
  metric_name = "CPUUtilization"
  statistic   = "Average"
  period      = 300

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.cloudshop_aurora_writer.identifier
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-aurora-high-cpu"
    Project = "CloudShop"
    Tier    = "Database"
  }
}
resource "aws_cloudwatch_metric_alarm" "aurora_high_acu" {
  alarm_name          = "cloudshop-tf-aurora-high-acu"
  alarm_description   = "Aurora writer is approaching maximum ACU capacity"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/RDS"
  metric_name = "ACUUtilization"
  statistic   = "Average"
  period      = 300

  evaluation_periods  = 2
  datapoints_to_alarm = 2
  threshold           = 80

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.cloudshop_aurora_writer.identifier
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-aurora-high-acu"
    Project = "CloudShop"
    Tier    = "Database"
  }
}
resource "aws_cloudwatch_metric_alarm" "aurora_high_connections" {
  alarm_name          = "cloudshop-tf-aurora-high-connections"
  alarm_description   = "Aurora writer has unusually high database connections"
  comparison_operator = "GreaterThanOrEqualToThreshold"

  namespace   = "AWS/RDS"
  metric_name = "DatabaseConnections"
  statistic   = "Maximum"
  period      = 60

  evaluation_periods  = 3
  datapoints_to_alarm = 3
  threshold           = 15

  dimensions = {
    DBInstanceIdentifier = aws_rds_cluster_instance.cloudshop_aurora_writer.identifier
  }

  treat_missing_data = "notBreaching"
  actions_enabled    = true

  alarm_actions = [aws_sns_topic.monitoring_alerts.arn]
  ok_actions    = [aws_sns_topic.monitoring_alerts.arn]

  tags = {
    Name    = "cloudshop-tf-aurora-high-connections"
    Project = "CloudShop"
    Tier    = "Database"
  }
}