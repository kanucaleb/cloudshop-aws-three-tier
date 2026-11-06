
# ============================================================
# CLOUDSHOP - AMAZON SNS MONITORING TOPIC
# Existing AWS resource imported into Terraform
# Region: eu-west-2
# ============================================================

resource "aws_sns_topic" "cloudshop_monitoring_managed" {

  name = "cloudshop-monitoring-alerts"

  display_name = ""

  lifecycle {
    prevent_destroy = true
  }
}
