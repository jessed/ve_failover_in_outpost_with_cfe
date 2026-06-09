# Client settings
clients = {
  prefix                  = "jessnet-clients"
  host_prefix             = "opc"
  cidr                    = "10.210.0.0/16"
  count                   = 1
  data_ip_count           = 0                         # Num of data-plane addresses (self + vs)
  domain                  = "us-west-2.compute.internal"
  ami                     = "ami-0ec80d5648a86ec47"
  #instance_type           = "t2.micro"
  instance_type           = "m5.2xlarge"
  ntp_server              = "tick.ucla.edu"
  timezone                = "America/Los_Angeles"
  work_dir                = "/tmp/cloud_init"
  log_file                = "cloud_init.log"
  user_name               = "ubuntu"
  nginx_cfg               = "empty_file"
}
