
# ============================================================
# CLOUDSHOP - CLOUDWATCH MONITORING ALARMS
# Existing AWS resources managed through Terraform imports
# Region: eu-west-2
# ============================================================

locals {
  cloudshop_monitoring_sns_arn = "arn:aws:sns:eu-west-2:899535647482:cloudshop-monitoring-alerts"
}

# ============================================================
# 1. EC2 HIGH CPU ALARM
# ============================================================

resource "aws_cloudwatch_metric_alarm" "ec2_high_cpu_managed" {

  alarm_name = "cloudshop-ec2-high-cpu"

  alarm_description = "CloudShop EC2 CPU monitoring: Triggers when average CPU utilization exceeds 80% over a 5-minute period. Sends notification through Amazon SNS."

  namespace           = "AWS/EC2"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  threshold           = 80
  comparison_operator = "GreaterThanOrEqualToThreshold"

  treat_missing_data = "missing"

  dimensions = {
    InstanceId = "i-06881579334756a21"
  }

  actions_enabled = true

  alarm_actions = [
    local.cloudshop_monitoring_sns_arn
  ]

  ok_actions                = []
  insufficient_data_actions = []

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}

# ============================================================
# 2. AURORA SERVERLESS V2 HIGH ACU ALARM
# ============================================================

resource "aws_cloudwatch_metric_alarm" "rds_high_acu_managed" {

  alarm_name = "cloudshop-rds-high-acu"

  alarm_description = "Alerts when CloudShop Aurora Serverless v2 ACU utilization exceeds 80% for two consecutive 5-minute periods"

  namespace           = "AWS/RDS"
  metric_name         = "ACUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  dimensions = {
    DBInstanceIdentifier = "cloudshop-db-instance-1"
  }

  actions_enabled = true

  alarm_actions = [
    local.cloudshop_monitoring_sns_arn
  ]

  ok_actions                = []
  insufficient_data_actions = []

  tags = {
    Environment = "Development"
    ManagedBy   = "Manual"
    Name        = "cloudshop-rds-high-acu"
    Project     = "CloudShop"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# ============================================================
# 3. AURORA HIGH DATABASE CONNECTIONS ALARM
# ============================================================

resource "aws_cloudwatch_metric_alarm" "rds_high_connections_managed" {

  alarm_name = "cloudshop-rds-high-connections"

  alarm_description = "Alerts when CloudShop Aurora MySQL records more than 5 database connections within a 1-minute period during controlled testing."

  namespace           = "AWS/RDS"
  metric_name         = "DatabaseConnections"
  statistic           = "Maximum"
  period              = 60
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 5
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  dimensions = {
    DBInstanceIdentifier = "cloudshop-db-instance-1"
  }

  actions_enabled = true

  alarm_actions = [
    local.cloudshop_monitoring_sns_arn
  ]

  ok_actions                = []
  insufficient_data_actions = []

  tags = {
    Environment = "Development"
    ManagedBy   = "Manual"
    Name        = "cloudshop-rds-high-connections"
    Project     = "CloudShop"
  }

  lifecycle {
    prevent_destroy = true
  }
}

# ============================================================
# 4. AURORA HIGH CPU ALARM
# ============================================================

resource "aws_cloudwatch_metric_alarm" "rds_high_cpu_managed" {

  alarm_name = "cloudshop-rds-high-cpu"

  alarm_description = "Alerts when CloudShop Aurora MySQL CPU utilization exceeds 80% over a 5-minute period."

  namespace           = "AWS/RDS"
  metric_name         = "CPUUtilization"
  statistic           = "Average"
  period              = 300
  evaluation_periods  = 1
  datapoints_to_alarm = 1
  threshold           = 80
  comparison_operator = "GreaterThanThreshold"
  treat_missing_data  = "missing"

  dimensions = {
    DBInstanceIdentifier = "cloudshop-db-instance-1"
  }

  actions_enabled = true

  alarm_actions = [
    local.cloudshop_monitoring_sns_arn
  ]

  ok_actions                = []
  insufficient_data_actions = []

  tags = {
    Component   = "Monitoring"
    Environment = "Dev"
    ManagedBy   = "Manual"
    Project     = "CloudShop"
  }

  lifecycle {
    prevent_destroy = true
  }
}
