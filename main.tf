terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.12.0"
    }
  }
}

provider "aws" {
  shared_credentials_files  = [local.credentials.file]
  profile                   = local.credentials.profile
  region                    = var.region
}

# Create BIG-IP VPC
module "outpost_vpc" {
  source                    = "./modules/network"
  vpc                       = local.outpost
  f5_common                 = local.f5_common
}

# Create client VPC
module "client_vpc" {
  source                    = "./modules/network"
  vpc                       = local.client_vpc
  f5_common                 = local.f5_common
}

## Create server VPC
module "server_vpc" {
  source                    = "./modules/network"
  vpc                       = local.server_vpc
  f5_common                 = local.f5_common
}

# Create IAM role and policy
# Used by BIG-IP for:
#   downloading config file from S3, 
#   using CFE
#   ASG operations (when deployed as autoscale-group)
module "bigip_iam" {
  source                    = "./modules/iam"
  iam                       = var.iam.bigip
}

# Used by hosts to enable Amazon Session Manager
module "host_iam" {
  source                    = "./modules/iam"
  iam                       = var.iam.hosts
}

module "outpost_s3" {
  source                    = "./modules/storage"
  s3                        = var.s3
  f5_common                 = local.f5_common
  iam_policy                = module.bigip_iam.policy
}

## Enabled metadata IDMSv2 (authentication)
#module "secure_metadata" {
#  source                    = "./modules/secure_metadata"
#}

## Enable VPC peering between outpost VPC and server VPC
module "peering_outpost_server" {
  source                    = "./modules/vpc_peering"
  outpost_id                = module.outpost_vpc.vpc_id
  outpost_cidr              = local.outpost.cidr
  outpost_rtb               = module.outpost_vpc.rtb_id
  server_id                 = module.server_vpc.vpc_id
  server_cidr               = local.server_vpc.cidr
  server_rtb                = module.server_vpc.rtb_id
  client_id                 = module.client_vpc.vpc_id
  client_cidr               = local.client_vpc.cidr
  client_rtb                = module.client_vpc.rtb_id
}

# Create security groups for management traffic
module "outpost_mgmt_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.mgmt
  vpc_id                    = module.outpost_vpc.vpc_id
}

module "client_mgmt_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.mgmt
  vpc_id                    = module.client_vpc.vpc_id
}

module "server_mgmt_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.mgmt
  vpc_id                    = module.server_vpc.vpc_id
}

# Create security groups for data-plane
module "outpost_data_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.data
  vpc_id                    = module.outpost_vpc.vpc_id
}
module "client_data_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.data
  vpc_id                    = module.client_vpc.vpc_id
}
module "server_data_sg" {
  source                    = "./modules/security_group"
  sg                        = var.secgroups.data
  vpc_id                    = module.server_vpc.vpc_id
}

## Create Big-IP VM
module "bigip" {
  source                    = "./modules/bigip"
  bigip                     = var.bigip
  f5_common                 = local.f5_common
  vpc                       = module.outpost_vpc.vpc_out
  mgmt_subnet               = module.outpost_vpc.mgmt_subnet
  data_subnet               = module.outpost_vpc.data_subnet 
  mgmt_sg_id                = module.outpost_mgmt_sg.id
  data_sg_id                = module.outpost_data_sg.id
  instance_profile          = module.bigip_iam.instance_profile
  aws_f5_key                = var.aws_f5_key
  s3_bucket_name            = var.s3.name
}

# Create client VM
module "hosts" {
  source                    = "./modules/host"
  hosts                     = var.clients
  f5_common                 = local.f5_common
  mgmt_subnet_id            = module.client_vpc.mgmt_subnet.id
  data_subnet_id            = module.client_vpc.data_subnet.id
  data_cidr                 = local.client_vpc.data_cidr
  sg_id                     = [module.client_mgmt_sg.id,module.client_data_sg.id]
  instance_profile          = module.host_iam.instance_profile
  #ep_name                   = module.ep_interface.ep_name
}

# Create server VM
module "server_hosts" {
  source                    = "./modules/host"
  hosts                     = var.servers
  f5_common                 = local.f5_common
  mgmt_subnet_id            = module.server_vpc.mgmt_subnet.id
  data_subnet_id            = module.server_vpc.data_subnet.id
  data_cidr                 = local.server_vpc.data_cidr
  sg_id                     = [module.server_mgmt_sg.id,module.server_data_sg.id]
  instance_profile          = module.host_iam.instance_profile
  #ep_name                   = module.ep_interface.ep_name
}
