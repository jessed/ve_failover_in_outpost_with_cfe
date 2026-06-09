# create VPC
resource "aws_vpc" "main" {
  cidr_block                  = var.vpc.cidr
  instance_tenancy            = "default"
  enable_dns_hostnames        = true
  enable_dns_support          = true
  tags = {
    Name                      = var.vpc.name
  }
}

resource "aws_subnet" "mgmt" {
  vpc_id                      = aws_vpc.main.id
  cidr_block                  = var.vpc.mgmt_cidr
  availability_zone           = var.f5_common.zone
  tags = {
    Name                      = var.vpc.mgmt_name
  }
}

resource "aws_subnet" "data" {
  vpc_id                      = aws_vpc.main.id
  cidr_block                  = var.vpc.data_cidr
  availability_zone           = var.f5_common.zone
  tags = {
    Name                      = var.vpc.data_name
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id                      = aws_vpc.main.id
  tags = {
    Name                      = var.vpc.igw_name
  }
}

resource "aws_default_route_table" "rtb" {
  default_route_table_id      = aws_vpc.main.default_route_table_id
  tags = {
    Name                      = var.vpc.rtb_name
  }
}

resource "aws_route" "route" {
  route_table_id              = aws_default_route_table.rtb.id
  destination_cidr_block      = "0.0.0.0/0"
  gateway_id                  = aws_internet_gateway.igw.id
}

# Add a tag to the default network security group for easier 
# identification in the AWS console
resource "aws_default_security_group" "default" {
  vpc_id                      = aws_vpc.main.id
  tags = {
    Name                      = var.vpc.name
  }
}

