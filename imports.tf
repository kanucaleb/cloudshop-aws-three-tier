
# ==========================================
# CloudShop - Existing Subnet Imports
# ==========================================

# Public Subnets

import {
  to = aws_subnet.cloudshop_managed["public_1"]
  id = "subnet-0451781af91706e51"
}

import {
  to = aws_subnet.cloudshop_managed["public_2"]
  id = "subnet-08d87aa987fed4f84"
}

# Web Tier Subnets

import {
  to = aws_subnet.cloudshop_managed["web_1"]
  id = "subnet-0dcabe855f3a7c7a9"
}

import {
  to = aws_subnet.cloudshop_managed["web_2"]
  id = "subnet-089b2879672d0fbcc"
}

# App Tier Subnets

import {
  to = aws_subnet.cloudshop_managed["app_1"]
  id = "subnet-095f0e18d6216cf5e"
}

import {
  to = aws_subnet.cloudshop_managed["app_2"]
  id = "subnet-0cfb5d1977160edb1"
}

# Database Tier Subnets

import {
  to = aws_subnet.cloudshop_managed["db_1"]
  id = "subnet-0993f912f40b44a48"
}

import {
  to = aws_subnet.cloudshop_managed["db_2"]
  id = "subnet-0b6cfb52952d023ba"
}

# Import existing CloudShop Internet Gateway
import {
  to = aws_internet_gateway.cloudshop_managed
  id = "igw-07bb969f09ea38748"
}

# ==========================================
# Existing CloudShop Route Table Imports
# ==========================================

import {
  to = aws_route_table.cloudshop_managed["public"]
  id = "rtb-03666171c0f743667"
}

import {
  to = aws_route_table.cloudshop_managed["web"]
  id = "rtb-017b5d99e40f5da57"
}

import {
  to = aws_route_table.cloudshop_managed["app"]
  id = "rtb-0f47eb255381c8b1c"
}

import {
  to = aws_route_table.cloudshop_managed["db"]
  id = "rtb-080aec3690e91e203"
}


# ==========================================
# CloudShop - Route Table Association Imports
# ==========================================

# Public subnets
import {
  to = aws_route_table_association.cloudshop_managed["public_1"]
  id = "subnet-0451781af91706e51/rtb-03666171c0f743667"
}

import {
  to = aws_route_table_association.cloudshop_managed["public_2"]
  id = "subnet-08d87aa987fed4f84/rtb-03666171c0f743667"
}

# Web subnets
import {
  to = aws_route_table_association.cloudshop_managed["web_1"]
  id = "subnet-0dcabe855f3a7c7a9/rtb-017b5d99e40f5da57"
}

import {
  to = aws_route_table_association.cloudshop_managed["web_2"]
  id = "subnet-089b2879672d0fbcc/rtb-017b5d99e40f5da57"
}

# App subnets
import {
  to = aws_route_table_association.cloudshop_managed["app_1"]
  id = "subnet-095f0e18d6216cf5e/rtb-0f47eb255381c8b1c"
}

import {
  to = aws_route_table_association.cloudshop_managed["app_2"]
  id = "subnet-0cfb5d1977160edb1/rtb-0f47eb255381c8b1c"
}

# Database subnets
import {
  to = aws_route_table_association.cloudshop_managed["db_1"]
  id = "subnet-0993f912f40b44a48/rtb-080aec3690e91e203"
}

import {
  to = aws_route_table_association.cloudshop_managed["db_2"]
  id = "subnet-0b6cfb52952d023ba/rtb-080aec3690e91e203"
}

# ==========================================
# CloudShop - Security Group Imports
# ==========================================

import {
  to = aws_security_group.cloudshop_managed["public_alb"]
  id = "sg-068f5391844d0eb1e"
}

import {
  to = aws_security_group.cloudshop_managed["internal_alb"]
  id = "sg-0596de5a730975200"
}

import {
  to = aws_security_group.cloudshop_managed["web"]
  id = "sg-066cb7195540ccbfa"
}

import {
  to = aws_security_group.cloudshop_managed["app"]
  id = "sg-05b9466331820a4a6"
}

import {
  to = aws_security_group.cloudshop_managed["db"]
  id = "sg-00bdd26245c24f157"
}

# ==========================================
# CloudShop - Security Group Rule Imports
# ==========================================

# Inbound rules

import {
  to = aws_vpc_security_group_ingress_rule.public_http
  id = "sgr-0aa131cfe9df8e652"
}

import {
  to = aws_vpc_security_group_ingress_rule.public_https
  id = "sgr-0491e58d35e077022"
}

import {
  to = aws_vpc_security_group_ingress_rule.web_http
  id = "sgr-0ab3c44dbdda4e649"
}

import {
  to = aws_vpc_security_group_ingress_rule.internal_alb_http
  id = "sgr-041a6f8815afccce2"
}

import {
  to = aws_vpc_security_group_ingress_rule.app_tcp
  id = "sgr-0f8aeede664e1e50f"
}

import {
  to = aws_vpc_security_group_ingress_rule.db_mysql
  id = "sgr-002bba4286890f043"
}

# Outbound rules

import {
  to = aws_vpc_security_group_egress_rule.cloudshop["public_alb"]
  id = "sgr-03f85a9b4e236d8a0"
}

import {
  to = aws_vpc_security_group_egress_rule.cloudshop["internal_alb"]
  id = "sgr-07d6739477edeb212"
}

import {
  to = aws_vpc_security_group_egress_rule.cloudshop["web"]
  id = "sgr-0e52a853c2ec77394"
}

import {
  to = aws_vpc_security_group_egress_rule.cloudshop["app"]
  id = "sgr-01e81054187970ed2"
}

import {
  to = aws_vpc_security_group_egress_rule.cloudshop["db"]
  id = "sgr-0678cb1036751d406"
}

# ==========================================
# CloudShop - Launch Template Imports
# ==========================================

import {
  to = aws_launch_template.cloudshop_web_managed
  id = "lt-0f966828597a914f5"
}

import {
  to = aws_launch_template.cloudshop_app_managed
  id = "lt-07be1fece6315079b"
}


# ==========================================
# CloudShop - Auto Scaling Group Imports
# ==========================================

import {
  to = aws_autoscaling_group.cloudshop_app_managed
  id = "cloudshop-app-asg"
}

import {
  to = aws_autoscaling_group.cloudshop_web_managed
  id = "cloudshop-web-asg"
}

# ==========================================
# CloudShop - Aurora Cluster Import
# ==========================================

import {
  to = aws_rds_cluster.cloudshop_managed
  id = "cloudshop-db"
}


# ==========================================
# CloudShop - RDS Subnet Group Import
# ==========================================

import {
  to = aws_db_subnet_group.cloudshop_managed
  id = "cloudshop-db-subnet-group"
}

# ==========================================
# CloudShop - Aurora DB Instance Import
# ==========================================

import {
  to = aws_rds_cluster_instance.cloudshop_managed
  id = "cloudshop-db-instance-1"
}


# ==========================================
# CloudShop - IAM Role Imports
# ==========================================

import {
  to = aws_iam_role.cloudshop_app_managed
  id = "cloudshop-app-ec2-role"
}

import {
  to = aws_iam_role.cloudshop_web_managed
  id = "cloudshop-ec2-ssm-role"
}

# ==========================================
# CloudShop - IAM Instance Profile Imports
# ==========================================

import {
  to = aws_iam_instance_profile.cloudshop_app_managed
  id = "cloudshop-app-ec2-role"
}

import {
  to = aws_iam_instance_profile.cloudshop_web_managed
  id = "cloudshop-ec2-ssm-role"
}

# ==========================================
# CloudShop - Secrets Manager Import
# ==========================================

import {
  to = aws_secretsmanager_secret.cloudshop_database_managed
  id = "arn:aws:secretsmanager:eu-west-2:899535647482:secret:cloudshop/database/credentials-dGHZUy"
}

# ==========================================
# CloudShop - Route 53 Zone Import
# ==========================================

import {
  to = aws_route53_zone.cloudshop_internal_managed
  id = "Z10060451OK2XUARN3S7Z"
}

# ==========================================
# CloudShop - Internal API DNS Import
# ==========================================

import {
  to = aws_route53_record.cloudshop_internal_api_managed
  id = "Z10060451OK2XUARN3S7Z_api.cloudshop.internal_A"
}

# ==========================================
# CloudShop - CloudWatch Alarm Imports
# ==========================================

import {
  to = aws_cloudwatch_metric_alarm.ec2_high_cpu_managed
  id = "cloudshop-ec2-high-cpu"
}

import {
  to = aws_cloudwatch_metric_alarm.rds_high_acu_managed
  id = "cloudshop-rds-high-acu"
}

import {
  to = aws_cloudwatch_metric_alarm.rds_high_connections_managed
  id = "cloudshop-rds-high-connections"
}

import {
  to = aws_cloudwatch_metric_alarm.rds_high_cpu_managed
  id = "cloudshop-rds-high-cpu"
}

# ============================================================
# CLOUDSHOP - SNS TOPIC IMPORT
# ============================================================

import {
  to = aws_sns_topic.cloudshop_monitoring_managed
  id = "arn:aws:sns:eu-west-2:899535647482:cloudshop-monitoring-alerts"
}

# ============================================================
# CLOUDSHOP - SNS EMAIL SUBSCRIPTION IMPORT
# ============================================================

import {
  to = aws_sns_topic_subscription.cloudshop_email_managed
  id = "arn:aws:sns:eu-west-2:899535647482:cloudshop-monitoring-alerts:820e0064-2870-4385-9ff0-71d96489b04d"
}

# ============================================================
# CLOUDSHOP - ACM CERTIFICATE IMPORT
# ============================================================

import {
  to = aws_acm_certificate.cloudshop_managed
  id = "arn:aws:acm:eu-west-2:899535647482:certificate/cb551b08-e167-46d4-89f5-149d3668fef5"
}

# ============================================================
# CLOUDSHOP - TARGET GROUP IMPORTS
# ============================================================

import {
  to = aws_lb_target_group.cloudshop_web_managed
  id = "arn:aws:elasticloadbalancing:eu-west-2:899535647482:targetgroup/cloudshop-web-tg/cc63fbd2c50f1e5c"
}

import {
  to = aws_lb_target_group.cloudshop_app_managed
  id = "arn:aws:elasticloadbalancing:eu-west-2:899535647482:targetgroup/cloudshop-app-tg/a1f14ce8ec8a09a6"
}

# ============================================================
# CLOUDSHOP - CLOUDWATCH DASHBOARD IMPORT
# ============================================================

import {
  to = aws_cloudwatch_dashboard.cloudshop_managed
  id = "CloudShop-Monitoring-Dashboard"
}
