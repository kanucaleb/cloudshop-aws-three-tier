
# ==========================================
# CloudShop - Existing Secrets Manager Secret
# ==========================================

resource "aws_secretsmanager_secret" "cloudshop_database_managed" {
  name = "cloudshop/database/credentials"

  description = null

  force_overwrite_replica_secret = false
  recovery_window_in_days        = 30

  tags = {}

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      force_overwrite_replica_secret,
      recovery_window_in_days
    ]
  }
}
