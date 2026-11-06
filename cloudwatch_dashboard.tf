
# ============================================================
# CLOUDSHOP - EXISTING CLOUDWATCH MONITORING DASHBOARD
# Region: eu-west-2
# ============================================================

resource "aws_cloudwatch_dashboard" "cloudshop_managed" {

  dashboard_name = "CloudShop-Monitoring-Dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 11
        height = 5

        properties = {
          view    = "timeSeries"
          stacked = false

          metrics = [
            [
              "AWS/RDS",
              "CPUUtilization",
              "DBInstanceIdentifier",
              "cloudshop-db-instance-1",
              {
                period = 60
              }
            ]
          ]

          region = "eu-west-2"
          title  = "Aurora CPU Utilization"
        }
      },

      {
        type   = "metric"
        x      = 6
        y      = 6
        width  = 10
        height = 8

        properties = {
          view    = "timeSeries"
          stacked = false

          metrics = [
            [
              "AWS/RDS",
              "ACUUtilization",
              "DBInstanceIdentifier",
              "cloudshop-db-instance-1",
              {
                period = 60
              }
            ]
          ]

          region = "eu-west-2"
          title  = "Aurora ACU Utilization"
        }
      },

      {
        type   = "metric"
        x      = 12
        y      = 0
        width  = 10
        height = 6

        properties = {
          view    = "timeSeries"
          stacked = false

          metrics = [
            [
              "AWS/RDS",
              "DatabaseConnections",
              "DBInstanceIdentifier",
              "cloudshop-db-instance-1",
              {
                period = 60
              }
            ]
          ]

          region = "eu-west-2"
          title  = "Aurora Database Connections"
        }
      },

      {
        type   = "alarm"
        x      = 0
        y      = 14
        width  = 22
        height = 8

        properties = {
          title = ""

          alarms = [
            "arn:aws:cloudwatch:eu-west-2:899535647482:alarm:cloudshop-ec2-high-cpu",
            "arn:aws:cloudwatch:eu-west-2:899535647482:alarm:cloudshop-rds-high-acu",
            "arn:aws:cloudwatch:eu-west-2:899535647482:alarm:cloudshop-rds-high-connections",
            "arn:aws:cloudwatch:eu-west-2:899535647482:alarm:cloudshop-rds-high-cpu"
          ]
        }
      }
    ]
  })

  lifecycle {
    prevent_destroy = true
  }
}
