variable "bigip"            {}
variable "clients"          {}
variable "servers"          {}
variable "secgroups"        {}
variable "s3"               {}
variable "iam"              {}

locals {
  secrets                   = jsondecode(file("${path.module}/secrets.json"))
  credentials = {
    file                    = local.secrets.file
    profile                 = local.secrets.profile_name
  }
}

# BU details
variable "tenant"           { default = "OUTPOST" }
variable "prefix"           { default = "att_outpost" }
variable "public_domain"    { default = "att.jessnet.net" }

# AWS defaults 
variable "owner"            { default = "c.driskill@f5.com" }
variable "owner_id"         { default = "065972273535" }
variable "region"           { default = "us-west-2" }
variable "avail_zone"       { default = "us-west-2a" }
variable "aws_f5_key"       { default = "jesse-aws" }

# Global vars
variable "rg_name"          { default = "jessnet_att_outpost" }
variable "security_group"   { default = "jessnet_att_outpost" }
# 67.160.68.207  - Jesse home
# 204.107.19.4    - AT&T Bothell
variable "allowed_src"      { default = ["67.160.68.207", "204.107.19.4"] }

# Outpost vars
variable "outpost" {
  default = {
    name                    = "jessnet-bigip"
    cidr                    = "10.200.0.0/16"
  }
}

# VPC vars
locals {
  outpost = {
    name                    = var.outpost.name
    cidr                    = var.outpost.cidr
    rtb_name                = "jessnet_rtb"
    igw_name                = "jessnet_igw"
    secure_src              = flatten([var.allowed_src])
    sec_group               = "jessnet_lab_secgrp"
    mgmt_name               = "${var.outpost.name}.mgmt"
    mgmt_cidr               = cidrsubnet(var.outpost.cidr, 8, 0)    # x.x.0.0/24
    data_name               = "${var.outpost.name}.data"
    data_cidr               = cidrsubnet(var.outpost.cidr, 8, 10)   # x.x.10.0/24
  }
  client_vpc = {
    name                    = var.clients.prefix
    cidr                    = var.clients.cidr
    sec_group               = "jessnet_client_secgrp"
    secure_src              = flatten([var.allowed_src])
    mgmt_name               = format("%s.mgmt", var.clients.prefix)
    mgmt_cidr               = cidrsubnet(var.clients.cidr, 8, 0)    # x.x.0.0/24
    data_name               = format("%s.data", var.clients.prefix)
    data_cidr               = cidrsubnet(var.clients.cidr, 8, 10)    # x.x.10.0/24
    rtb_name                = format("%s_rtb", var.clients.prefix)
    igw_name                = format("%s_igw", var.clients.prefix)
  }
  server_vpc = {
    name                    = var.servers.prefix
    cidr                    = var.servers.cidr
    sec_group               = "jessnet_server_secgrp"
    secure_src              = flatten([var.allowed_src])
    mgmt_name               = format("%s.mgmt", var.servers.prefix)
    mgmt_cidr               = cidrsubnet(var.servers.cidr, 8, 0)    # x.x.0.0/24
    data_name               = format("%s.data", var.servers.prefix)
    data_cidr               = cidrsubnet(var.servers.cidr, 8, 10)    # x.x.10.0/24
    rtb_name                = format("%s_rtb", var.servers.prefix)
    igw_name                = format("%s_igw", var.servers.prefix)
  }
  pls = {
    sec_group_name          = "jessnet-ep_secgrp"
  }
}

# Endpoint Service vars
locals { 
  ssm_svcs                  = [ "ssm", "ssmmessages", "ec2messages" ]
  ep_svc = {
    require_acceptance      = false
    name                    = "jessnet-pls"
  }
}


locals {
  secure_src                = [ "67.160.68.207/32"]
  all                       = [ "0.0.0.0/0" ]

  f5_common = {
    owner                   = var.owner
    owner_id                = var.owner_id
    tags = {
      owner                 = var.owner
      owner_id              = var.owner_id
    }

    region                  = var.region
    zone                    = var.avail_zone
    key                     = var.aws_f5_key

    use_cloud_storage       = 0
    use_cloud_config        = 1
    ltm_cloud_config        = "bigip_conf"

    use_bigiq_license       = 0
    cloud_init_log          = "bigip_onboarding.log"
    #blob_name               = "ltm_config.conf-template"   # cloud storage config blob
    cfg_dir                 = "/shared/cloud_init"
    ACR                     = "unused"
    DO_file                 = "f5-declarative-onboarding-1.47.0-14.noarch.rpm"
    AS3_file                = "f5-appsvcs-3.55.0-12.noarch.rpm"
    TS_file                 = "f5-telemetry-1.40.0-1.noarch.rpm"
    CFE_file                = "f5-cloud-failover-2.4.0-0.noarch.rpm"
    bigip_user              = local.secrets.bigip_user
    bigip_pass              = local.secrets.bigip_pass
    bigiq_host              = local.secrets.bigiq_host
    bigiq_port              = local.secrets.bigiq_port
    bigiq_user              = local.secrets.bigiq_user
    bigiq_pass              = local.secrets.bigiq_pass
    bigiq_lic_type          = "licensePool"
    bigiq_lic_pool          = "azure_test"
    bigiq_lic_measure       = "yearly"
    bigip_lic_assign_type   = "UNREACHABLE"
    bigip_lic_hypervisor    = "aws"
    bigip_lic_tenant        = var.tenant
    bigip_lic_overwrite     = "true"
    bigip_reachable         = "false"
    ts_region               = "us-west-2"
    ts_type                 = "AWS_CloudWatch"
    ts_log_group            = "f5telemetry"
    ts_log_stream           = "default"
    ts_username             = "accesskey"
    ts_passphrase           = "ciphertext"
  }
}

