# BIG-IP variables
bigip = {
  use_asg                 = 0
  prefix                  = "awsop"
  count                   = 1
  domain                  = "us-west-2.compute.internal"
  instance_type           = "m5.2xlarge"
  data_ip_count           = 1                         # Num of data-plane addresses (self + snat)
  ip4_prefix_count        = 1                         # Num of /28 prefixes to assign

  # volume options: https://docs.aws.amazon.com/ebs/latest/userguide/ebs-volume-types.html
  volume_type             = "gp2"                     # EBS volume type
  volume_size             = 100                       # 100 GB
  volume_encrypted        = false

  # standalone vars
  nodes                   = 1


  # ASG vars
  asg_name                = "outpost"
  data_ip_count           = 0                         # Num of data-plane addresses (self + vs)
  asg_min                 = 1
  asg_max                 = 1
  monitor_grace_period    = 120
  do_json_file            = "do_1nic_payg.json"

  ami                     = "ami-00942c735deca0c8a"   # v17.1.1.4-0.100.9, Good, 5Gbs

  ntp_server              = "tick.ucla.edu"
  timezone                = "America/Los_Angeles"
}
