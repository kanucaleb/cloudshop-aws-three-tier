
# Existing CloudShop CloudWatch alarm names
locals {
  cloudshop_alarm_names = {
    ec2_cpu         = "cloudshop-ec2-high-cpu"
    rds_acu         = "cloudshop-rds-high-acu"
    rds_connections = "cloudshop-rds-high-connections"
    rds_cpu         = "cloudshop-rds-high-cpu"
  }
}

# Document existing CloudWatch alarm names
output "cloudshop_cloudwatch_alarm_names" {
  value = local.cloudshop_alarm_names
}
