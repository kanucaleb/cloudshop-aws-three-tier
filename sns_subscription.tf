
# ============================================================
# CLOUDSHOP - EXISTING SNS EMAIL SUBSCRIPTION
# ============================================================

resource "aws_sns_topic_subscription" "cloudshop_email_managed" {

  topic_arn = aws_sns_topic.cloudshop_monitoring_managed.arn

  protocol = "email"

  endpoint = "kanucaleb.kc@gmail.com"

  raw_message_delivery = false

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      confirmation_timeout_in_minutes,
      endpoint_auto_confirms
    ]
  }
}
