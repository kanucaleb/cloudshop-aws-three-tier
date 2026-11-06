# Existing CloudShop subnets

locals {
  cloudshop_subnets = {
    public_1 = "subnet-0451781af91706e51"
    public_2 = "subnet-08d87aa987fed4f84"

    web_1 = "subnet-0dcabe855f3a7c7a9"
    web_2 = "subnet-089b2879672d0fbcc"

    app_1 = "subnet-095f0e18d6216cf5e"
    app_2 = "subnet-0cfb5d1977160edb1"

    db_1 = "subnet-0993f912f40b44a48"
    db_2 = "subnet-0b6cfb52952d023ba"
  }
}

# Read the existing subnets from AWS
data "aws_subnet" "cloudshop" {
  for_each = local.cloudshop_subnets

  id = each.value
}

# Show subnet names and availability zones
output "cloudshop_subnet_details" {
  value = {
    for name, subnet in data.aws_subnet.cloudshop :
    name => {
      id   = subnet.id
      cidr = subnet.cidr_block
      az   = subnet.availability_zone
    }
  }
}

# Reference the existing CloudShop Internet Gateway
data "aws_internet_gateway" "cloudshop" {
  filter {
    name   = "attachment.vpc-id"
    values = [data.aws_vpc.cloudshop.id]
  }
}

# Display the Internet Gateway ID
output "cloudshop_igw_id" {
  value = data.aws_internet_gateway.cloudshop.id
}

# Existing CloudShop route tables
locals {
  cloudshop_route_tables = {
    public = "rtb-03666171c0f743667"
    web    = "rtb-017b5d99e40f5da57"
    app    = "rtb-0f47eb255381c8b1c"
    db     = "rtb-080aec3690e91e203"
  }
}

# Reference existing route tables
data "aws_route_table" "cloudshop" {
  for_each       = local.cloudshop_route_tables
  route_table_id = each.value
}

# Display route table information
output "cloudshop_route_table_ids" {
  value = {
    for name, rt in data.aws_route_table.cloudshop :
    name => rt.id
  }
}

# Existing CloudShop security groups
locals {
  cloudshop_security_groups = {
    public_alb   = "sg-068f5391844d0eb1e"
    internal_alb = "sg-0596de5a730975200"
    web          = "sg-066cb7195540ccbfa"
    app          = "sg-05b9466331820a4a6"
    db           = "sg-00bdd26245c24f157"
  }
}

# Reference existing security groups
data "aws_security_group" "cloudshop" {
  for_each = local.cloudshop_security_groups
  id       = each.value
}

# Display security group IDs
output "cloudshop_security_group_ids" {
  value = {
    for name, sg in data.aws_security_group.cloudshop :
    name => sg.id
  }
}
