# Reference the existing CloudShop VPC
data "aws_vpc" "cloudshop" {
  id = "vpc-0c936fb929b3fa3ba"
}

# Display the existing VPC ID
output "cloudshop_vpc_id" {
  value = data.aws_vpc.cloudshop.id
}

# Display the existing VPC CIDR
output "cloudshop_vpc_cidr" {
  value = data.aws_vpc.cloudshop.cidr_block
}

# Find all existing CloudShop subnets
data "aws_subnets" "cloudshop" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.cloudshop.id]
  }
}

# Output the existing subnet IDs
output "cloudshop_subnet_ids" {
  value = sort(data.aws_subnets.cloudshop.ids)
}