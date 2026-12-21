resource "aws_db_subnet_group" "cloudshop_db_subnet_group" {
  name        = "cloudshop-tf-db-subnet-group"
  description = "Private database subnets for CloudShop Aurora MySQL"

  subnet_ids = [
    aws_subnet.cloudshop_subnets["db_1"].id,
    aws_subnet.cloudshop_subnets["db_2"].id
  ]

  tags = {
    Name = "cloudshop-tf-db-subnet-group"
  }
}
# ==========================================
# Step 2: Aurora MySQL Serverless v2 Cluster
# ==========================================

resource "aws_rds_cluster" "cloudshop_aurora" {
  cluster_identifier = "cloudshop-tf-aurora"

  # Database engine


  # Database configuration

  # Database configuration

  engine         = "aurora-mysql"
  engine_mode    = "provisioned"
  engine_version = "8.0.mysql_aurora.3.10.2"

  database_name = "cloudshop"

  # Master database username
  master_username = "cloudshopadmin"

  # AWS generates and securely manages
  # the master password in Secrets Manager.
  manage_master_user_password = true

  # Private database networking
  db_subnet_group_name = aws_db_subnet_group.cloudshop_db_subnet_group.name

  vpc_security_group_ids = [
    aws_security_group.database.id
  ]

  # Encryption at rest
  storage_encrypted = true

  # Aurora Serverless v2 auto-pause
  serverlessv2_scaling_configuration {
    min_capacity             = 0
    max_capacity             = 2
    seconds_until_auto_pause = 300
  }

  # Backup configuration
  backup_retention_period = 1

  # Deletion settings for development

  # Protect the database against accidental deletion
  deletion_protection = true
  skip_final_snapshot = false

  final_snapshot_identifier = "cloudshop-tf-aurora-final"

  tags = {
    Name = "cloudshop-tf-aurora"
  }
}

# ==========================================
# Step 3: Aurora Serverless v2 DB Instance
# ==========================================

resource "aws_rds_cluster_instance" "cloudshop_aurora_writer" {
  identifier = "cloudshop-tf-aurora-writer"

  cluster_identifier = aws_rds_cluster.cloudshop_aurora.id

  instance_class = "db.serverless"
  engine         = aws_rds_cluster.cloudshop_aurora.engine
  engine_version = aws_rds_cluster.cloudshop_aurora.engine_version

  publicly_accessible = false

  auto_minor_version_upgrade = true

  tags = {
    Name = "cloudshop-tf-aurora-writer"
  }
}
