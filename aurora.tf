
# ==========================================
# CloudShop - Existing Aurora MySQL Cluster
# ==========================================

resource "aws_rds_cluster" "cloudshop_managed" {
  cluster_identifier = "cloudshop-db"

  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.10.3"
  engine_mode    = "provisioned"

  database_name   = "webappdb"
  master_username = "admin"
  port            = 3306

  db_subnet_group_name = "cloudshop-db-subnet-group"

  vpc_security_group_ids = [
    aws_security_group.cloudshop_managed["db"].id
  ]

  storage_encrypted       = true
  deletion_protection     = false
  backup_retention_period = 7

  preferred_backup_window      = "01:48-02:18"
  preferred_maintenance_window = "sat:05:21-sat:05:51"

  db_cluster_parameter_group_name = "default.aurora-mysql8.0"

  copy_tags_to_snapshot               = true
  iam_database_authentication_enabled = false
  enable_http_endpoint                = false

  serverlessv2_scaling_configuration {
    min_capacity             = 0
    max_capacity             = 2
    seconds_until_auto_pause = 300
  }

  tags = {}

  lifecycle {
    prevent_destroy = true

    ignore_changes = [
      master_password
    ]
  }
}
