# Reference existing CloudShop Aurora cluster
data "aws_rds_cluster" "cloudshop" {
  cluster_identifier = "cloudshop-db"
}

# Display non-sensitive Aurora configuration
output "cloudshop_database_details" {
  value = {
    identifier = data.aws_rds_cluster.cloudshop.cluster_identifier
    engine     = data.aws_rds_cluster.cloudshop.engine
    database   = data.aws_rds_cluster.cloudshop.database_name
  }
}
