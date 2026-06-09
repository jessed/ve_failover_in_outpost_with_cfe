# IAM policies
iam = {
  bigip = {
    instance_profile_name   = "bigip_instance_profile"
    role_name               = "jesse_bigip_iam_role"
    role_policy             = "jesse_bigip_iam_policy"
    role_file               = "iam_role-bigip.json"
    policy_file             = "iam_policy-bigip.json"
    external_id             = "12345"
  }
  hosts = {
    instance_profile_name   = "host_instance_profile"
    role_name               = "jesse_host_iam_role"
    role_policy             = "jesse_host_iam_policy"
    role_file               = "iam_role-host.json"
    policy_file             = "iam_policy-host.json"
    external_id             = "67890"
  }
}
