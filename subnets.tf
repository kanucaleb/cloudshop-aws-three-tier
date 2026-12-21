locals {
  subnets = {
    public_1 = {
      cidr = "10.20.1.0/24"
      az   = "eu-west-2a"
      tier = "Public"
    }

    public_2 = {
      cidr = "10.20.2.0/24"
      az   = "eu-west-2b"
      tier = "Public"
    }

    web_1 = {
      cidr = "10.20.11.0/24"
      az   = "eu-west-2a"
      tier = "Web"
    }

    web_2 = {
      cidr = "10.20.12.0/24"
      az   = "eu-west-2b"
      tier = "Web"
    }

    app_1 = {
      cidr = "10.20.21.0/24"
      az   = "eu-west-2a"
      tier = "App"
    }

    app_2 = {
      cidr = "10.20.22.0/24"
      az   = "eu-west-2b"
      tier = "App"
    }

    db_1 = {
      cidr = "10.20.31.0/24"
      az   = "eu-west-2a"
      tier = "Database"
    }

    db_2 = {
      cidr = "10.20.32.0/24"
      az   = "eu-west-2b"
      tier = "Database"
    }
  }
}

resource "aws_subnet" "cloudshop_subnets" {
  for_each = local.subnets

  vpc_id            = aws_vpc.cloudshop_vpc.id
  cidr_block        = each.value.cidr
  availability_zone = each.value.az

  map_public_ip_on_launch = false

  tags = {
    Name = "cloudshop-terraform-${each.key}"
    Tier = each.value.tier
  }
}
