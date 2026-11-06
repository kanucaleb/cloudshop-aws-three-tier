
# ==========================================
# CloudShop - Existing Aurora DB Instance
# ==========================================

resource "aws_rds_cluster_instance" "cloudshop_managed" {
  identifier = "cloudshop-db-instance-1"

  cluster_identifier = aws_rds_cluster.cloudshop_managed.id

  instance_class = "db.serverless"

  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.10.3"

  availability_zone = "eu-west-2a"

  db_subnet_group_name = aws_db_subnet_group.cloudshop_managed.name

  db_parameter_group_name = "default.aurora-mysql8.0"

  publicly_accessible = false

  promotion_tier = 0

  auto_minor_version_upgrade = true

  monitoring_interval = 0

  performance_insights_enabled = false

  tags = {}

  lifecycle {
    prevent_destroy = true
  }
}
